//
//  AGFitSummaryRebuilder.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 28/11/26.
//

import Foundation
import AGCore
import FitnessUnits

/// What the rebuilder did to one summary message.
public struct AGFitRebuiltMessageReport {

	/// The position of the message in the message list.
	public let index: Int

	/// The global message number (19 Lap, 18 Session, 34 Activity).
	public let messageNumber: UInt16

	/// The fields that the rebuilder calculated again.
	public let recalculatedFields: [UInt8]

	/// The fields that the rebuilder copied from the original message.
	///
	/// These fields are copied from the original message and are not recalculated. Their values can be out of date.
	public let copiedFields: AGFitCopiedFields

	/// Fields that the factory made, but the original message did not have. The rebuilder removed them.
	public let removedFields: [UInt8]

	/// Maximum fields where the original value was higher than the recalculated value. The rebuilder kept the original value.
	///
	/// The device can calculate a maximum from data that is not in the records (for example max power).
	/// A conversion only adds records, so a maximum cannot go down.
	/// It is always empty for `AGFitMaximumRule.recalculate`.
	public let keptOriginalMaximumFields: [UInt8]

	/// The total_ascent and total_descent fields, with the original and the new value. See `AGFitAscentRule`.
	public let adjustedFields: [AGFitAdjustedField]

	/// Fields of the original message that the rebuilder cannot calculate after the edit. The rebuilder removed them.
	///
	/// This list is separate from `removedFields`, which holds fields that the original message did not have.
	public let deviceOnlyFields: [UInt8]
}

/// A field that the rebuilder adjusted from the original value. See `AGFitAscentRule`.
public struct AGFitAdjustedField: Equatable {
	/// The field number.
	public let fieldNumber: UInt8
	/// The value in the original message.
	public let originalValue: Double
	/// The value in the rebuilt message, before the message rounds it.
	public let newValue: Double
	/// How the rebuilder set the new value.
	public let method: AGFitAscentRule.Method
}

/// The result of `AGFitSummaryRebuilder.rebuild(messages:baseline:)`.
public struct AGFitSummaryRebuildResult {

	/// All messages. Each Lap, Session and Activity message is rebuilt. All other messages are unchanged.
	public let messages: [AGFitMessage]

	/// One report for each rebuilt message.
	public let reports: [AGFitRebuiltMessageReport]
}

/// Calculates the Lap, Session and Activity messages of a FIT file again, from its records and timer events.
///
/// The rebuilder replays the Records and the timer Events through `AGFitAccumulator`.
/// It skips Paused Records (65280). It ends a lap at the timestamp of each original Lap message.
/// It builds the new messages with `AGFitSummaryMessageFactory` and puts each one at the position of the original.
///
/// Each new message has the same fields as the original:
/// - The rebuilder removes fields that the original does not have.
/// - It copies each original field that it did not calculate. The report lists these fields as copied.
/// - It copies the Lap and Session `event` field (Garmin writes "lap" in the Session).
/// - For max speed, heart rate, cadence and power, `maximumRule` sets the value (see `AGFitMaximumRule`).
/// - For total_ascent and total_descent, `AGFitAscentRule` sets the value from the original value.
///
/// Other rules:
/// - avg_cadence does not count zero cadence, and is truncated. This gives the Garmin value.
/// - total_calories comes from the accumulated Record calories (field 33) when the Records have them.
///   Else it comes from `profile` with the heart rate model. Else the rebuilder copies it.
/// - total_elapsed_time keeps the original time from the end of the elapsed time to the timestamp,
///   while the timestamp does not change (see `AGFitSummaryBaseline.Entry.elapsedEndOffset(timestamp:)`).
///   Thus the times keep their fractions of a second.
/// - The Activity local_timestamp keeps the original offset from the timestamp.
/// - The rebuilder does not change a course file (file type 6).
public struct AGFitSummaryRebuilder {

	/// Age, weight and sex for the calorie calculation.
	/// If nil, the rebuilder uses the User Profile message of the file. If the file has none, calories are copied.
	public var profile: AGFitProfile?

	/// FTP in watts for IF and TSS. If nil, the rebuilder uses the Session threshold power (field 45).
	public var ftp: Double?

	/// The smallest altitude change in meters that counts for ascent and descent.
	/// See `AGFitPowerMetricsCalculator.ascentAndDescent(records:threshold:)`.
	public var altitudeThreshold: Double

	/// How the rebuilder sets the maximum fields. See `AGFitMaximumRule`.
	public var maximumRule: AGFitMaximumRule

	private let metrics = AGFitPowerMetricsCalculator()

	public init(
		profile: AGFitProfile? = nil,
		ftp: Double? = nil,
		altitudeThreshold: Double = AGFitPowerMetricsCalculator.defaultAltitudeThreshold,
		maximumRule: AGFitMaximumRule = .keepHigherOriginal
	) {
		self.profile = profile
		self.ftp = ftp
		self.altitudeThreshold = altitudeThreshold
		self.maximumRule = maximumRule
	}

	/// Rebuilds the summary messages.
	///
	/// - Parameters:
	///   - messages: All messages of the file, in file order.
	///   - baseline: The summary values before the edit. Make it from the messages before the trim or the
	///     conversion. For a rebuild with no change, make it from `messages` with `AGFitSummaryEdit.none`.
	///     A baseline made after the edit hides the change: the timer time and the ascent keep the old values.
	/// - Returns: The new message list and a report for each rebuilt message.
	///   For a course file, the messages with no change and no reports.
	public func rebuild(messages: [AGFitMessage], baseline: AGFitSummaryBaseline) -> AGFitSummaryRebuildResult {
		if Self.isCourse(messages) {
			return AGFitSummaryRebuildResult(messages: messages, reports: [])
		}
		let profile = self.profile ?? messages.lazy.compactMap(AGFitUserProfile.init).compactMap { AGFitProfile(userProfile: $0) }.first

		var state = RebuildState()
		var output = messages
		var reports: [AGFitRebuiltMessageReport] = []

		for (index, message) in messages.enumerated() {
			switch message.kind {
			case .event:
				if let event = AGFitEvent(message) {
					state.handle(event: event)
				}
			case .pausedRecord:
				// Paused records are not part of the timer time.
				continue
			case .record:
				if let record = AGFitRecord(message) {
					state.handle(record: record)
				}
			case .lap, .session, .activity:
				let context = SummaryContext(index: index, profile: profile, baseline: baseline)
				if let result = rebuildSummary(message, context: context, state: &state) {
					output[index] = result.message
					reports.append(result.report)
				}
			default:
				break
			}
		}

		return AGFitSummaryRebuildResult(messages: output, reports: reports)
	}

	// MARK: - Lap, Session and Activity

	/// The values that each summary message of one rebuild uses.
	private struct SummaryContext {
		let index: Int
		let profile: AGFitProfile?
		let baseline: AGFitSummaryBaseline
	}

	/// Rebuilds one Lap, Session or Activity message, and makes its report.
	/// - Returns: Nil when the message is not a valid Lap, Session or Activity message.
	private func rebuildSummary(
		_ message: AGFitMessage,
		context: SummaryContext,
		state: inout RebuildState
	) -> (message: AGFitMessage, report: AGFitRebuiltMessageReport)? {
		let rebuilt: RebuiltSummary
		if let lap = AGFitLap(message) {
			rebuilt = rebuildLap(lap, state: &state, profile: context.profile, baseline: context.baseline)
		} else if let session = AGFitSession(message) {
			rebuilt = rebuildSession(session, state: &state, profile: context.profile, baseline: context.baseline)
		} else if let activity = AGFitActivity(message) {
			let factory = AGFitSummaryMessageFactory(sport: .generic, subSport: .generic)
			let date = activity.timestamp ?? state.lastRecordDate ?? Date()
			let activityMessage = factory.activity(
				date: date,
				totalTimerTime: Self.activityTimerTime(original: activity, state: state),
				numberOfSessions: UInt16(clamping: state.sessionCount),
				localTimeOffset: context.baseline.entry(for: message)?.localTimeOffset
			).message
			rebuilt = RebuiltSummary(message: activityMessage, ascent: AscentResult())
		} else {
			return nil
		}
		let report = finalize(rebuilt.message, original: message, index: context.index, ascent: rebuilt.ascent)
		return (rebuilt.message, report)
	}

	/// The ascent and descent outcomes of one rebuilt message, by field number.
	private struct AscentResult {
		var outcomes: [UInt8: AGFitAscentRule.Outcome] = [:]
	}

	/// A rebuilt Lap or Session, with the ascent outcomes.
	private struct RebuiltSummary {
		let message: AGFitMessage
		let ascent: AscentResult
	}

	private func rebuildLap(
		_ lap: AGFitLap,
		state: inout RebuildState,
		profile: AGFitProfile?,
		baseline: AGFitSummaryBaseline
	) -> RebuiltSummary {
		let lapData = state.accumulator.lapData.currentData
		let date = lap.timestamp ?? state.lastRecordDate ?? lapData.startDate
		let start = lap.startTime ?? lapData.startDate
		let entry = baseline.entry(for: lap.message)

		let times = state.lapTimes(date: date, start: start, endOffset: entry?.elapsedEndOffset(timestamp: date) ?? 0)
		let elapsed = times.elapsed
		let timer = entry?.timerTime(calculated: times.timer) ?? times.timer
		let distance = state.lastDistance.map { $0 - state.lapStartDistance }

		var values = summaryValues(records: state.lapRecords, caloriesBase: state.lapCaloriesBase, profile: profile)
		let ascent = ascentResult(fields: (ascent: 21, descent: 22), original: lap.message,
								  after: state.lapRecords, baseline: baseline, values: &values)
		values.totalElapsedTime = elapsed
		values.totalTimerTime = timer
		values.totalDistance = distance
		values.averageSpeed = distance.flatMap { timer > 0 ? $0 / timer : nil }

		let factory = AGFitSummaryMessageFactory(sport: lap.sportType ?? .generic,
												 subSport: lap.subSportType ?? .generic)
		let rebuilt = factory.lap(date: date, lapData: lapData, values: values)
		// Use the same speed fields as the original (standard 13/14 or enhanced 110/111).
		if lap.message.rawData(for: 110) == nil && lap.message.rawData(for: 111) == nil {
			rebuilt.moveSpeedToStandardFields()
		}

		state.endLap(at: date, timer: timer, distance: distance ?? 0)
		return RebuiltSummary(message: rebuilt.message, ascent: ascent)
	}

	private func rebuildSession(
		_ session: AGFitSession,
		state: inout RebuildState,
		profile: AGFitProfile?,
		baseline: AGFitSummaryBaseline
	) -> RebuiltSummary {
		let sessionData = state.accumulator.sessionData.currentData
		let date = session.timestamp ?? state.lastRecordDate ?? sessionData.startDate
		let start = session.startTime ?? sessionData.startDate
		let entry = baseline.entry(for: session.message)

		let times = state.sessionTimes(date: date, start: start, endOffset: entry?.elapsedEndOffset(timestamp: date) ?? 0)
		let elapsed = times.elapsed
		// With laps, the timer time is the sum of the lap timer times, which are already adjusted.
		let timer = state.sessionLapCount > 0 ? times.timer : (entry?.timerTime(calculated: times.timer) ?? times.timer)
		let distance = state.sessionLapCount > 0 ? state.sessionDistance : state.lastDistance

		var values = summaryValues(records: state.sessionRecords, caloriesBase: state.sessionCaloriesBase, profile: profile)
		let ascent = ascentResult(fields: (ascent: 22, descent: 23), original: session.message,
								  after: state.sessionRecords, baseline: baseline, values: &values)
		values.totalElapsedTime = elapsed
		values.totalTimerTime = timer
		values.totalDistance = distance
		values.averageSpeed = distance.flatMap { timer > 0 ? $0 / timer : nil }

		let ftp = self.ftp ?? session.thresholdPower?.converted(to: .watts).value
		values.thresholdPower = ftp
		if let ftp, let normalizedPower = values.normalizedPower,
		   let intensityFactor = metrics.intensityFactor(normalizedPower: normalizedPower, ftp: ftp) {
			values.intensityFactor = intensityFactor
			values.trainingStressScore = metrics.trainingStressScore(normalizedPower: normalizedPower,
																	 intensityFactor: intensityFactor,
																	 duration: timer,
																	 ftp: ftp)
		}

		let factory = AGFitSummaryMessageFactory(sport: session.sportType ?? .generic,
												 subSport: session.subSportType ?? .generic)
		let rebuilt = factory.session(date: date,
											 sessionData: sessionData,
											 numberOfLaps: UInt16(clamping: max(state.sessionLapCount, 1)),
											 values: values)
		// Use the same speed fields as the original (standard 14/15 or enhanced 124/125).
		if session.message.rawData(for: 124) == nil && session.message.rawData(for: 125) == nil {
			rebuilt.moveSpeedToStandardFields()
		}

		state.endSession(at: date, timer: timer, elapsed: elapsed,
						 originalElapsed: session.totalElapsedTime?.converted(to: .seconds).value ?? elapsed)
		return RebuiltSummary(message: rebuilt.message, ascent: ascent)
	}

	/// Applies `AGFitAscentRule` to total_ascent and total_descent, and puts the new values in `values`.
	///
	/// - Parameters:
	///   - fields: The field numbers of total_ascent and total_descent in this message.
	///     The fields are in whole meters, with no scale, in a Lap and a Session.
	///   - original: The original message. The Records before the edit come from its baseline entry.
	///     When the baseline does not have the message, the rule treats the Records as not changed.
	///   - after: The Records of the message after the edit.
	private func ascentResult(
		fields: (ascent: UInt8, descent: UInt8),
		original: AGFitMessage,
		after: [AGFitRecord],
		baseline: AGFitSummaryBaseline,
		values: inout AGFitSummaryValues
	) -> AscentResult {
		var result = AscentResult()
		let before = baseline.entry(for: original)?.records ?? after
		for direction in [AGFitAscentRule.Direction.ascent, .descent] {
			let field = direction == .ascent ? fields.ascent : fields.descent
			let usesWahooField = direction == .ascent ? baseline.usesWahooAscentField : baseline.usesWahooDescentField
			let outcome = AGFitAscentRule.outcome(direction: direction,
												  original: original.rawNumericValue(for: field),
												  records: AGFitAscentRule.Records(before: before, after: after),
												  usesWahooTrimRule: baseline.edit == .trim && usesWahooField,
												  threshold: altitudeThreshold)
			result.outcomes[field] = outcome
			if case .value(let value, _, _) = outcome {
				if direction == .ascent {
					values.totalAscent = value
				} else {
					values.totalDescent = value
				}
			}
		}
		return result
	}

	/// The calculated timer time of each Lap and Session, by object identity. `AGFitSummaryBaseline` uses it
	/// as "calculated before".
	///
	/// The replay is the same as in `rebuild(messages:baseline:)`, with the original times of each message.
	/// A Session with laps gets the sum of the calculated lap timer times.
	static func calculatedTimerTimes(messages: [AGFitMessage]) -> [ObjectIdentifier: TimeInterval] {
		var state = RebuildState()
		var times: [ObjectIdentifier: TimeInterval] = [:]
		for message in messages {
			switch message.kind {
			case .event:
				if let event = AGFitEvent(message) {
					state.handle(event: event)
				}
			case .record:
				if let record = AGFitRecord(message) {
					state.handle(record: record)
				}
			case .lap:
				guard let lap = AGFitLap(message) else { break }
				let lapData = state.accumulator.lapData.currentData
				let date = lap.timestamp ?? state.lastRecordDate ?? lapData.startDate
				let start = lap.startTime ?? lapData.startDate
				let offset = AGFitSummaryBaseline.Entry.elapsedEndOffset(
					timestamp: date, startTime: start,
					elapsedTime: lap.totalElapsedTime?.converted(to: .seconds).value,
					timerTime: lap.totalTimerTime?.converted(to: .seconds).value)
				let timer = state.lapTimes(date: date, start: start, endOffset: offset).timer
				times[ObjectIdentifier(message)] = timer
				state.endLap(at: date, timer: timer, distance: 0)
			case .session:
				guard let session = AGFitSession(message) else { break }
				let sessionData = state.accumulator.sessionData.currentData
				let date = session.timestamp ?? state.lastRecordDate ?? sessionData.startDate
				let start = session.startTime ?? sessionData.startDate
				let offset = AGFitSummaryBaseline.Entry.elapsedEndOffset(
					timestamp: date, startTime: start,
					elapsedTime: session.totalElapsedTime?.converted(to: .seconds).value,
					timerTime: session.totalTimerTime?.converted(to: .seconds).value)
				let sessionTimes = state.sessionTimes(date: date, start: start, endOffset: offset)
				times[ObjectIdentifier(message)] = sessionTimes.timer
				state.endSession(at: date, timer: sessionTimes.timer, elapsed: sessionTimes.elapsed,
								 originalElapsed: sessionTimes.elapsed)
			default:
				break
			}
		}
		return times
	}

	/// True when the File ID message says that the file is a course (file type 6).
	static func isCourse(_ messages: [AGFitMessage]) -> Bool {
		messages.lazy.compactMap(AGFitFileId.init).first?.fileType?.rawValue == courseFileType
	}

	/// The FIT file type of a course.
	static let courseFileType = 6

	/// The Activity total timer time, with the same meaning as in the original file.
	///
	/// The FIT profile says total_timer_time excludes pauses. Wahoo ELEMNT writes the elapsed time (with pauses) in this field.
	/// If the original value is equal to the original elapsed time of the sessions (±1 s), the rebuilder writes the new elapsed time.
	/// Otherwise it writes the new timer time.
	private static func activityTimerTime(original: AGFitActivity, state: RebuildState) -> TimeInterval {
		if let originalValue = original.totalTimerTime?.converted(to: .seconds).value,
		   abs(originalValue - state.originalSessionElapsedTime) <= 1 {
			return state.activityElapsedTime
		}
		return state.activityTimerTime
	}

	/// The values that come from the record list and not from the accumulator.
	///
	/// Ascent and descent are not here. `ascentResult` sets them with `AGFitAscentRule`.
	///
	/// - Parameters:
	///   - records: The Records of the Lap or Session.
	///   - caloriesBase: The accumulated calories at the end of the previous Lap or Session. Nil at the start.
	///   - profile: The profile for the heart rate calorie model.
	private func summaryValues(
		records: [AGFitRecord],
		caloriesBase: Double?,
		profile: AGFitProfile?
	) -> AGFitSummaryValues {
		var values = AGFitSummaryValues()
		values.averageCadence = Self.averageCadence(records: records)
		values.normalizedPower = metrics.normalizedPower(records: records)
		values.totalWork = metrics.totalWork(records: records)
		values.totalCalories = Self.accumulatedCalories(records: records, base: caloriesBase)
			?? metrics.calories(records: records, profile: profile)
		return values
	}

	/// The average cadence of the Records, without zero cadence.
	///
	/// Garmin does not count zero cadence. The Garmin test file gives 67.59 rpm, and the device writes 67.
	/// Wahoo ELEMNT writes 79 for the ELEMNT ROAM test file, where this rule gives 75.8. No rule found gives 79.
	///
	/// - Returns: Nil when no Record has cadence. 0 when all cadence is 0.
	static func averageCadence(records: [AGFitRecord]) -> Double? {
		let cadences = records.compactMap { $0.cadence?.value }
		guard cadences.isEmpty == false else { return nil }
		let pedalling = cadences.filter { $0 > 0 }
		guard pedalling.isEmpty == false else { return 0 }
		return pedalling.reduce(0, +) / Double(pedalling.count)
	}

	/// The calories from the accumulated Record calories (field 33): the last value − `base`.
	///
	/// - Parameters:
	///   - records: The Records of the Lap or Session.
	///   - base: The last value before these Records. Nil uses the first value in `records`.
	/// - Returns: Nil when no Record has the field.
	static func accumulatedCalories(records: [AGFitRecord], base: Double?) -> Double? {
		guard let first = records.lazy.compactMap(\.accumulatedCalories).first,
			  let last = records.reversed().lazy.compactMap(\.accumulatedCalories).first else {
			return nil
		}
		return max(0, last - (base ?? first))
	}

	/// The maximum fields of each summary message: max speed (standard and enhanced), max heart rate, max cadence and max power.
	static let maximumFields: [UInt16: Set<UInt8>] = [
		19: [14, 111, 16, 18, 20],
		18: [15, 125, 17, 19, 21],
	]

	/// The fields that the rebuilder copies from the original Lap and Session: the `event` field (0).
	static let originalValueFields: Set<UInt8> = [0]

	/// Gives the rebuilt message the same fields as the original, and makes the report.
	///
	/// `maximumRule` sets the maximum fields. See `AGFitMaximumRule`.
	/// `ascent` has the ascent and descent outcomes. See `AGFitAscentRule`.
	private func finalize(
		_ rebuilt: AGFitMessage,
		original: AGFitMessage,
		index: Int,
		ascent: AscentResult
	) -> AGFitRebuiltMessageReport {
		let extraFields = Set(rebuilt.fieldNumbers).subtracting(original.fieldNumbers)
		rebuilt.removeFields(extraFields)
		if original.kind == .lap || original.kind == .session {
			rebuilt.removeFields(Self.originalValueFields)
		}

		// Device-only fields: the rebuilder cannot calculate them after the edit. Remove them, and do not copy them.
		let deviceOnly = Set(ascent.outcomes.compactMap { field, outcome in
			outcome == .removed && original.fieldNumbers.contains(field) ? field : nil
		})
		rebuilt.removeFields(deviceOnly)
		let adjusted = ascent.outcomes.sorted { $0.key < $1.key }.compactMap { field, outcome -> AGFitAdjustedField? in
			guard case .value(let value, let originalValue, let method) = outcome else { return nil }
			return AGFitAdjustedField(fieldNumber: field, originalValue: originalValue, newValue: value, method: method)
		}

		let recalculated = rebuilt.fieldNumbers

		// Keep a higher original maximum.
		var keptMaximums: [UInt8] = []
		let maximums = maximumRule == .keepHigherOriginal ? (Self.maximumFields[original.globalNumber] ?? []) : []
		for field in maximums.sorted() {
			guard let originalValue = original.rawNumericValue(for: field),
				  let rebuiltValue = rebuilt.rawNumericValue(for: field),
				  originalValue > rebuiltValue else {
				continue
			}
			let others = Set(original.fieldNumbers).subtracting([field])
			rebuilt.copyFields(from: original, excluding: others)
			keptMaximums.append(field)
		}

		// These fields are copied from the original message and are not recalculated. Their values can be out of date.
		let copied = rebuilt.copyFields(from: original, excluding: Set(recalculated).union(deviceOnly))

		return AGFitRebuiltMessageReport(index: index,
										 messageNumber: original.globalNumber,
										 recalculatedFields: recalculated,
										 copiedFields: copied,
										 removedFields: extraFields.sorted(),
										 keptOriginalMaximumFields: keptMaximums,
										 adjustedFields: adjusted,
										 deviceOnlyFields: deviceOnly.sorted())
	}
}

// MARK: - Replay state

/// The state of the replay, between two summary messages.
private struct RebuildState {

	let accumulator = AGFitAccumulator()

	var lapRecords: [AGFitRecord] = []
	var sessionRecords: [AGFitRecord] = []
	var lastRecordDate: Date?
	var lastDistance: Double?

	/// The last accumulated Record calories (field 33).
	var lastCalories: Double?
	/// `lastCalories` at the end of the previous Lap and Session.
	var lapCaloriesBase: Double?
	var sessionCaloriesBase: Double?

	/// The distance at the end of the previous lap.
	var lapStartDistance: Double = 0

	/// Paused time of the current lap and session, from completed pauses.
	private var lapPaused: TimeInterval = 0
	private var sessionPaused: TimeInterval = 0
	private var lapPausedSince: Date?
	private var sessionPausedSince: Date?

	/// The start of the current pause, if the timer is stopped.
	private var pausedSince: Date?

	var sessionLapCount = 0
	var sessionTimerTime: TimeInterval = 0
	var sessionDistance: Double?
	var activityTimerTime: TimeInterval = 0
	var activityElapsedTime: TimeInterval = 0
	/// The sum of the elapsed times in the original Session messages.
	var originalSessionElapsedTime: TimeInterval = 0
	var sessionCount = 0

	mutating func handle(event: AGFitEvent) {
		guard event.isTimer, let date = event.timestamp else {
			return
		}
		switch event.timerEventType {
		case .start:
			if let pausedSince {
				lapPaused += date.timeIntervalSince(max(pausedSince, lapPausedSince ?? pausedSince))
				sessionPaused += date.timeIntervalSince(max(pausedSince, sessionPausedSince ?? pausedSince))
				self.pausedSince = nil
				lapPausedSince = nil
				sessionPausedSince = nil
			}
		case .stop, .stopAll:
			if pausedSince == nil {
				pausedSince = date
			}
		default:
			break
		}
		accumulator.event(event: event)
	}

	mutating func handle(record: AGFitRecord) {
		accumulator.accumulateRecord(record: record)
		lapRecords.append(record)
		sessionRecords.append(record)
		lastRecordDate = record.timestamp ?? lastRecordDate
		if let distance = record.distance?.converted(to: .meters).value {
			lastDistance = distance
		}
		lastCalories = record.accumulatedCalories ?? lastCalories
	}

	/// The elapsed time and the calculated timer time of the current lap.
	///
	/// - Parameters:
	///   - date: The Lap timestamp.
	///   - start: The Lap start time.
	///   - endOffset: The time from the end of the elapsed time to the timestamp.
	///     See `AGFitSummaryBaseline.Entry.elapsedEndOffset(timestamp:)`.
	func lapTimes(date: Date, start: Date, endOffset: TimeInterval) -> (elapsed: TimeInterval, timer: TimeInterval) {
		let elapsedEnd = date.addingTimeInterval(-endOffset)
		let elapsed = elapsedEnd.timeIntervalSince(start)
		return (elapsed, max(0, elapsed - lapPausedTime(until: elapsedEnd, since: start)))
	}

	/// The elapsed time and the calculated timer time of the current session.
	/// With laps, the timer time is the sum of the lap timer times. See `lapTimes(date:start:endOffset:)`.
	func sessionTimes(date: Date, start: Date, endOffset: TimeInterval) -> (elapsed: TimeInterval, timer: TimeInterval) {
		let elapsedEnd = date.addingTimeInterval(-endOffset)
		let elapsed = elapsedEnd.timeIntervalSince(start)
		if sessionLapCount > 0 {
			return (elapsed, sessionTimerTime)
		}
		return (elapsed, max(0, elapsed - sessionPausedTime(until: elapsedEnd, since: start)))
	}

	/// The paused time of the current lap, up to `date`, including a pause that has not ended.
	func lapPausedTime(until date: Date, since start: Date) -> TimeInterval {
		lapPaused + openPause(until: date, since: max(start, lapPausedSince ?? start))
	}

	/// The paused time of the current session, up to `date`, including a pause that has not ended.
	func sessionPausedTime(until date: Date, since start: Date) -> TimeInterval {
		sessionPaused + openPause(until: date, since: max(start, sessionPausedSince ?? start))
	}

	private func openPause(until date: Date, since start: Date) -> TimeInterval {
		guard let pausedSince else { return 0 }
		return max(0, date.timeIntervalSince(max(pausedSince, start)))
	}

	mutating func endLap(at date: Date, timer: TimeInterval, distance: Double) {
		// A lap can end while the timer is stopped. The accumulator cannot roll a paused lap,
		// so resume, roll the lap and pause again at the same time.
		if accumulator.state == .paused {
			accumulator.event(event: .resume, at: date)
			accumulator.event(event: .lap, at: date)
			accumulator.event(event: .pause, at: date)
		} else {
			accumulator.event(event: .lap, at: date)
		}

		lapRecords = []
		lapCaloriesBase = lastCalories
		lapPaused = 0
		lapPausedSince = pausedSince == nil ? nil : date
		lapStartDistance = lastDistance ?? lapStartDistance
		sessionLapCount += 1
		sessionTimerTime += timer
		sessionDistance = (sessionDistance ?? 0) + distance
	}

	mutating func endSession(at date: Date, timer: TimeInterval, elapsed: TimeInterval, originalElapsed: TimeInterval) {
		activityElapsedTime += elapsed
		originalSessionElapsedTime += originalElapsed

		if accumulator.state == .paused {
			accumulator.event(event: .resume, at: date)
			accumulator.event(event: .session, at: date)
			accumulator.event(event: .pause, at: date)
		} else {
			accumulator.event(event: .session, at: date)
		}

		activityTimerTime += timer
		sessionCount += 1
		sessionRecords = []
		sessionCaloriesBase = lastCalories
		sessionPaused = 0
		sessionPausedSince = pausedSince == nil ? nil : date
		sessionLapCount = 0
		sessionTimerTime = 0
		sessionDistance = nil
	}
}
