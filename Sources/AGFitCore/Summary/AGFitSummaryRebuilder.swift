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
	public let keptOriginalMaximumFields: [UInt8]
}

/// The result of `AGFitSummaryRebuilder.rebuild(messages:)`.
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
/// - For max speed, heart rate, cadence and power, it keeps the original value when that value is higher.
///   The rebuilder assumes that the change only adds records (a Paused Record conversion does this).
public struct AGFitSummaryRebuilder {

	/// Age, weight and sex for the calorie calculation.
	/// If nil, the rebuilder uses the User Profile message of the file. If the file has none, calories are copied.
	public var profile: AGFitProfile?

	/// FTP in watts for IF and TSS. If nil, the rebuilder uses the Session threshold power (field 45).
	public var ftp: Double?

	/// The smallest altitude change in meters that counts for ascent and descent.
	/// See `AGFitPowerMetricsCalculator.ascentAndDescent(records:threshold:)`.
	public var altitudeThreshold: Double

	private let metrics = AGFitPowerMetricsCalculator()

	public init(profile: AGFitProfile? = nil,
				ftp: Double? = nil,
				altitudeThreshold: Double = AGFitPowerMetricsCalculator.defaultAltitudeThreshold) {
		self.profile = profile
		self.ftp = ftp
		self.altitudeThreshold = altitudeThreshold
	}

	/// Rebuilds the summary messages.
	///
	/// - Parameter messages: All messages of the file, in file order.
	/// - Returns: The new message list and a report for each rebuilt message.
	public func rebuild(messages: [AGFitMessage]) -> AGFitSummaryRebuildResult {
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
			case .lap:
				guard let lap = AGFitLap(message) else { break }
				let rebuilt = rebuildLap(lap, state: &state, profile: profile).message
				output[index] = rebuilt
				reports.append(Self.finalize(rebuilt, original: message, index: index))
			case .session:
				guard let session = AGFitSession(message) else { break }
				let rebuilt = rebuildSession(session, state: &state, profile: profile).message
				output[index] = rebuilt
				reports.append(Self.finalize(rebuilt, original: message, index: index))
			case .activity:
				guard let activity = AGFitActivity(message) else { break }
				let factory = AGFitSummaryMessageFactory(sport: .generic, subSport: .generic, backend: message.backend)
				let date = activity.timestamp ?? state.lastRecordDate ?? Date()
				let rebuilt = factory.activity(date: date,
											   totalTimerTime: Self.activityTimerTime(original: activity, state: state),
											   numberOfSessions: UInt16(clamping: state.sessionCount)).message
				output[index] = rebuilt
				reports.append(Self.finalize(rebuilt, original: message, index: index))
			default:
				break
			}
		}

		return AGFitSummaryRebuildResult(messages: output, reports: reports)
	}

	// MARK: - Lap and Session

	private func rebuildLap(_ lap: AGFitLap, state: inout RebuildState, profile: AGFitProfile?) -> AGFitLap {
		let lapData = state.accumulator.lapData.currentData
		let date = lap.timestamp ?? state.lastRecordDate ?? lapData.startDate
		let start = lap.startTime ?? lapData.startDate

		let elapsed = date.timeIntervalSince(start)
		let timer = max(0, elapsed - state.lapPausedTime(until: date, since: start))
		let distance = state.lastDistance.map { $0 - state.lapStartDistance }

		var values = summaryValues(records: state.lapRecords, profile: profile)
		values.totalElapsedTime = elapsed
		values.totalTimerTime = timer
		values.totalDistance = distance
		values.averageSpeed = distance.flatMap { timer > 0 ? $0 / timer : nil }

		let factory = AGFitSummaryMessageFactory(sport: lap.sportType ?? .generic,
												 subSport: lap.subSportType ?? .generic,
												 backend: lap.message.backend)
		let rebuilt = factory.lap(date: date, lapData: lapData, values: values)
		// Use the same speed fields as the original (standard 13/14 or enhanced 110/111).
		if lap.message.rawData(for: 110) == nil && lap.message.rawData(for: 111) == nil {
			rebuilt.moveSpeedToStandardFields()
		}

		state.endLap(at: date, timer: timer, distance: distance ?? 0)
		return rebuilt
	}

	private func rebuildSession(_ session: AGFitSession, state: inout RebuildState, profile: AGFitProfile?) -> AGFitSession {
		let sessionData = state.accumulator.sessionData.currentData
		let date = session.timestamp ?? state.lastRecordDate ?? sessionData.startDate
		let start = session.startTime ?? sessionData.startDate

		let elapsed = date.timeIntervalSince(start)
		let timer = state.sessionLapCount > 0 ? state.sessionTimerTime : max(0, elapsed - state.sessionPausedTime(until: date, since: start))
		let distance = state.sessionLapCount > 0 ? state.sessionDistance : state.lastDistance

		var values = summaryValues(records: state.sessionRecords, profile: profile)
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
												 subSport: session.subSportType ?? .generic,
												 backend: session.message.backend)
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
		return rebuilt
	}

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
	private func summaryValues(records: [AGFitRecord], profile: AGFitProfile?) -> AGFitSummaryValues {
		var values = AGFitSummaryValues()
		values.normalizedPower = metrics.normalizedPower(records: records)
		values.totalWork = metrics.totalWork(records: records)
		values.totalCalories = metrics.calories(records: records, profile: profile)
		if let ascentAndDescent = metrics.ascentAndDescent(records: records, threshold: altitudeThreshold) {
			values.totalAscent = ascentAndDescent.ascent
			values.totalDescent = ascentAndDescent.descent
		}
		return values
	}

	/// The maximum fields of each summary message: max speed (standard and enhanced), max heart rate, max cadence and max power.
	static let maximumFields: [UInt16: Set<UInt8>] = [
		19: [14, 111, 16, 18, 20],
		18: [15, 125, 17, 19, 21],
	]

	/// Gives the rebuilt message the same fields as the original, and makes the report.
	///
	/// For a maximum field, the rebuilder keeps the original value when it is higher than the recalculated value.
	/// This assumes that the change only adds records, which is true for a Paused Record conversion.
	private static func finalize(_ rebuilt: AGFitMessage, original: AGFitMessage, index: Int) -> AGFitRebuiltMessageReport {
		let extraFields = Set(rebuilt.fieldNumbers).subtracting(original.fieldNumbers)
		rebuilt.removeFields(extraFields)
		let recalculated = rebuilt.fieldNumbers

		// Keep a higher original maximum.
		var keptMaximums: [UInt8] = []
		for field in (maximumFields[original.globalNumber] ?? []).sorted() {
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
		let copied = rebuilt.copyFields(from: original, excluding: Set(recalculated))

		return AGFitRebuiltMessageReport(index: index,
										 messageNumber: original.globalNumber,
										 recalculatedFields: recalculated,
										 copiedFields: copied,
										 removedFields: extraFields.sorted(),
										 keptOriginalMaximumFields: keptMaximums)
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
		sessionPaused = 0
		sessionPausedSince = pausedSince == nil ? nil : date
		sessionLapCount = 0
		sessionTimerTime = 0
		sessionDistance = nil
	}
}
