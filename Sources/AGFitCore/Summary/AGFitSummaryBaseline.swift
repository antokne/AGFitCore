//
//  AGFitSummaryBaseline.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 3/12/26.
//

import Foundation

/// The summary values of a file before an edit. `AGFitSummaryRebuilder` compares them with the values after the edit.
///
/// Make the baseline from the message list before the trim or the conversion. The trimmer changes the times
/// of the kept Lap and Session messages in place, so a later baseline has the wrong times.
///
/// The baseline finds a Lap, Session or Activity message by object identity.
/// The trimmer and the converter keep the same objects for these messages.
public struct AGFitSummaryBaseline {

	/// The values of one Lap, Session or Activity message before the edit.
	struct Entry {
		/// The original timestamp.
		let timestamp: Date?
		/// The original start time. Nil for an Activity.
		let startTime: Date?
		/// The original total_elapsed_time, in seconds.
		let elapsedTime: TimeInterval?
		/// The original total_timer_time, in seconds.
		let timerTime: TimeInterval?
		/// The Records (20) of the message before the edit. A Lap or a Session has the Records between
		/// the message before it of the same type and itself, in file order. Paused Records are not included.
		let records: [AGFitRecord]
		/// Activity only: the original local_timestamp − timestamp, in seconds.
		let localTimeOffset: TimeInterval?
		/// The timer time that the rebuild calculates for the original Records and Events. Nil for an Activity.
		let calculatedTimerTime: TimeInterval?

		/// True when the original times are consistent: the message has an elapsed time and a timer time,
		/// and the timer time is not more than the elapsed time.
		/// Veloscope and Stradale write the timer time and the elapsed time in the wrong fields.
		var hasConsistentTimes: Bool {
			guard let elapsedTime, let timerTime else { return false }
			return timerTime <= elapsedTime + Self.timeTolerance
		}

		/// The timer time after the edit: original + (calculated after − calculated before).
		///
		/// The device measures pauses with fractions of a second, and the Events have whole seconds.
		/// This rule keeps the device value and changes only the part that the edit changes.
		///
		/// - Parameter calculated: The timer time that the rebuild calculates after the edit.
		/// - Returns: `calculated` when the original times are not consistent, or the baseline has no calculated value.
		func timerTime(calculated: TimeInterval) -> TimeInterval {
			guard hasConsistentTimes, let timerTime, let calculatedTimerTime else {
				return calculated
			}
			return max(0, timerTime + calculated - calculatedTimerTime)
		}

		/// The time from the end of the elapsed time to the timestamp, in seconds.
		///
		/// Garmin writes the Lap and Session timestamp some seconds after the elapsed time ends
		/// (in the Garmin test file, 25.566 s after the timer stop_all Event).
		/// The rebuild keeps this difference while the timestamp is the original timestamp.
		///
		/// - Parameter timestamp: The timestamp of the message after the edit.
		/// - Returns: 0 when the timestamp changed, or when the original values are not consistent:
		///   no times, timestamp − start time < elapsed time, or timer time > elapsed time
		///   (Veloscope and Stradale write the timer time and the elapsed time in the wrong fields).
		func elapsedEndOffset(timestamp: Date) -> TimeInterval {
			guard let originalTimestamp = self.timestamp, originalTimestamp == timestamp, let startTime else {
				return 0
			}
			return Self.elapsedEndOffset(timestamp: originalTimestamp, startTime: startTime,
										 elapsedTime: elapsedTime, timerTime: timerTime)
		}

		/// timestamp − start time − elapsed time of an original message, or 0 when the times are not consistent.
		/// See `elapsedEndOffset(timestamp:)`.
		static func elapsedEndOffset(
			timestamp: Date,
			startTime: Date,
			elapsedTime: TimeInterval?,
			timerTime: TimeInterval?
		) -> TimeInterval {
			guard let elapsedTime else { return 0 }
			let offset = timestamp.timeIntervalSince(startTime) - elapsedTime
			if offset < 0 || (timerTime ?? 0) > elapsedTime + timeTolerance {
				return 0
			}
			return offset
		}

		/// The tolerance for a time comparison, in seconds. FIT stores times in milliseconds.
		static let timeTolerance = 0.001
	}

	/// The change to the Records.
	public let edit: AGFitSummaryEdit

	/// True when the Wahoo `ascent` developer field of the Records is the same as the Session total_ascent.
	/// See `AGFitAscentRule`.
	let usesWahooAscentField: Bool

	/// True when the Wahoo `descent` developer field of the Records is the same as the Session total_descent.
	let usesWahooDescentField: Bool

	private let entries: [ObjectIdentifier: Entry]

	/// Makes the baseline.
	///
	/// - Parameters:
	///   - messages: All messages of the file before the edit, in file order.
	///   - edit: The edit that comes after.
	public init(messages: [AGFitMessage], edit: AGFitSummaryEdit) {
		self.edit = edit
		let calculatedTimes = AGFitSummaryRebuilder.calculatedTimerTimes(messages: messages)
		var entries: [ObjectIdentifier: Entry] = [:]
		var lapRecords: [AGFitRecord] = []
		var sessionRecords: [AGFitRecord] = []

		for message in messages {
			let id = ObjectIdentifier(message)
			switch message.kind {
			case .record:
				if let record = AGFitRecord(message) {
					lapRecords.append(record)
					sessionRecords.append(record)
				}
			case .lap:
				entries[id] = AGFitLap(message).map { Self.entry(lap: $0, records: lapRecords, timer: calculatedTimes[id]) }
				lapRecords = []
			case .session:
				entries[id] = AGFitSession(message).map {
					Self.entry(session: $0, records: sessionRecords, timer: calculatedTimes[id])
				}
				sessionRecords = []
			case .activity:
				entries[id] = AGFitActivity(message).map(Self.entry(activity:))
			default:
				break
			}
		}
		self.entries = entries

		let sessions = messages.lazy.compactMap(AGFitSession.init)
		let records = messages.lazy.filter { $0.kind == .record }.compactMap(AGFitRecord.init)
		usesWahooAscentField = AGFitAscentRule.developerFieldMatches(
			records: records,
			name: AGFitAscentRule.Direction.ascent.developerFieldName,
			sessionTotal: Self.sum(sessions.compactMap { $0.totalAscent?.converted(to: .meters).value })
		)
		usesWahooDescentField = AGFitAscentRule.developerFieldMatches(
			records: records,
			name: AGFitAscentRule.Direction.descent.developerFieldName,
			sessionTotal: Self.sum(sessions.compactMap { $0.totalDescent?.converted(to: .meters).value })
		)
	}

	private static func entry(lap: AGFitLap, records: [AGFitRecord], timer: TimeInterval?) -> Entry {
		Entry(timestamp: lap.timestamp,
			  startTime: lap.startTime,
			  elapsedTime: lap.totalElapsedTime?.converted(to: .seconds).value,
			  timerTime: lap.totalTimerTime?.converted(to: .seconds).value,
			  records: records,
			  localTimeOffset: nil,
			  calculatedTimerTime: timer)
	}

	private static func entry(session: AGFitSession, records: [AGFitRecord], timer: TimeInterval?) -> Entry {
		Entry(timestamp: session.timestamp,
			  startTime: session.startTime,
			  elapsedTime: session.totalElapsedTime?.converted(to: .seconds).value,
			  timerTime: session.totalTimerTime?.converted(to: .seconds).value,
			  records: records,
			  localTimeOffset: nil,
			  calculatedTimerTime: timer)
	}

	private static func entry(activity: AGFitActivity) -> Entry {
		var offset: TimeInterval?
		if let local = activity.message.rawNumericValue(for: localTimestampFieldNumber),
		   let timestamp = activity.message.rawNumericValue(for: timestampFieldNumber) {
			offset = local - timestamp
		}
		return Entry(timestamp: activity.timestamp,
					 startTime: nil,
					 elapsedTime: nil,
					 timerTime: activity.totalTimerTime?.converted(to: .seconds).value,
					 records: [],
					 localTimeOffset: offset,
					 calculatedTimerTime: nil)
	}

	/// The sum of the values, or nil when there are none.
	private static func sum<S: Sequence>(_ values: S) -> Double? where S.Element == Double {
		values.reduce(nil) { ($0 ?? 0) + $1 }
	}

	/// The values of `message` before the edit, or nil when the message was not in the baseline.
	func entry(for message: AGFitMessage) -> Entry? {
		entries[ObjectIdentifier(message)]
	}

	static let timestampFieldNumber: UInt8 = 253
	/// Activity local_timestamp.
	static let localTimestampFieldNumber: UInt8 = 5
}
