//
//  AGFitTrimmer.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 2/12/26.
//

import Foundation
import FITSwiftSDK

/// Deletes the start or the end of an activity.
///
/// The trim keeps the Records from `keepStart` to `keepEnd`. The trimmer does these steps:
/// 1. It deletes each Record and Paused Record outside the kept range.
/// 2. After a trim of the start, it subtracts the distance of the first kept Record
///    from each kept Record and Paused Record. The file then starts at 0 m.
/// 3. It deletes the timer Events outside the kept range. It adds a timer start Event at the first kept Record.
///    If the timer was stopped there, it also deletes the start Event that ended that pause.
///    If the timer runs at the last kept Record, it adds a timer stop Event there.
/// 4. It deletes other messages with a timestamp outside the kept time range.
///    It keeps the setup messages: File ID, File Creator, User Profile, Sport, Developer Data ID, Field Description,
///    and Device Info up to the last kept Record.
///    A message with no timestamp stays, if it is before the first Record or after the last Record of the file.
///    Between Records, it stays only in the kept range.
/// 5. It deletes each Lap and Session that has no kept Record. A Lap or a Session has the Records between
///    the message before it of the same type and itself, in file order. `AGFitSummaryRebuilder` uses the same rule.
/// 6. It sets the start time of the first kept Lap and Session, and the timestamp and end position
///    of the last kept Lap and Session. It sets the Activity timestamp after a trim of the end.
///    It numbers the `message_index` of the kept Laps and Sessions again from 0.
///
/// The trimmer changes some messages in place (distance, times, message index).
/// The other messages stay the same objects.
/// The trimmer does not recalculate the Lap, Session or Activity values.
/// Use `AGFitSummaryRebuilder` with `AGFitMaximumRule.recalculate` after the trim.
public struct AGFitTrimmer {

	/// The `timestamp` field number. It is the same in all FIT messages.
	static let timestampFieldNumber: UInt8 = 253

	/// The `message_index` field number. It is the same in all FIT messages.
	static let messageIndexFieldNumber: UInt8 = 254

	/// Messages that a trim always keeps.
	static let setupMessageNumbers: Set<UInt16> = [
		MesgNum.fileId.rawValue,
		MesgNum.fileCreator.rawValue,
		MesgNum.userProfile.rawValue,
		MesgNum.sport.rawValue,
		MesgNum.developerDataId.rawValue,
		MesgNum.fieldDescription.rawValue
	]

	public init() {}

	// MARK: - Validation

	/// Checks the trim points.
	///
	/// - Parameters:
	///   - messages: All messages of the file.
	///   - keepStart: The index of the first Record to keep. Nil keeps from the first Record.
	///   - keepEnd: The index of the last Record to keep. Nil keeps to the last Record.
	/// - Returns: The kept range of message indices (first kept Record to last kept Record),
	///   or the reason why the trim is not possible.
	public func validate(
		messages: [AGFitMessage],
		keepStart: Int?,
		keepEnd: Int?
	) -> Result<ClosedRange<Int>, AGFitTrimSelectionError> {
		for index in [keepStart, keepEnd].compactMap({ $0 }) {
			guard messages.indices.contains(index), messages[index].kind == .record,
				  AGFitRecord(messages[index])?.timestamp != nil else {
				return .failure(.notARecord(index: index))
			}
		}

		guard let firstRecord = messages.firstIndex(where: { $0.kind == .record }),
			  let lastRecord = messages.lastIndex(where: { $0.kind == .record }) else {
			return .failure(.tooFewRecords)
		}

		let start = keepStart ?? firstRecord
		let end = keepEnd ?? lastRecord
		guard start < end else {
			return .failure(.emptyRange)
		}
		guard start != firstRecord || end != lastRecord else {
			return .failure(.nothingToTrim)
		}
		guard messages[start...end].lazy.filter({ $0.kind == .record }).count >= 2 else {
			return .failure(.tooFewRecords)
		}
		for index in [start, end] where AGFitRecord(messages[index])?.timestamp == nil {
			return .failure(.notARecord(index: index))
		}
		return .success(start...end)
	}

	// MARK: - Trim

	/// Deletes the messages before `keepStart` and after `keepEnd`. See the type description for the steps.
	///
	/// - Parameters:
	///   - messages: All messages of the file, in file order.
	///   - keepStart: The index of the first Record to keep. Nil keeps from the first Record.
	///   - keepEnd: The index of the last Record to keep. Nil keeps to the last Record.
	/// - Returns: The trim, or the reason why the trim is not possible.
	public func trim(
		messages: [AGFitMessage],
		keepStart: Int?,
		keepEnd: Int?
	) -> Result<AGFitTrim, AGFitTrimSelectionError> {
		let range: ClosedRange<Int>
		switch validate(messages: messages, keepStart: keepStart, keepEnd: keepEnd) {
		case .success(let value):
			range = value
		case .failure(let error):
			return .failure(error)
		}
		// `validate` makes sure that the operation can be made.
		guard var operation = AGFitTrimOperation(messages: messages, range: range) else {
			return .failure(.tooFewRecords)
		}

		operation.markRecordsEventsAndOtherMessages()
		let events = operation.timerEvents()
		operation.markEmptyLapsAndSessions()
		let removedDistance = operation.removedDistance()
		operation.rebaseDistance()
		operation.setSummaryTimes()

		var counts = AGFitTrimCounts()
		for (index, message) in messages.enumerated() where operation.keep[index] == false {
			counts.add(message)
		}

		return .success(AGFitTrim(messages: operation.output(startEvent: events.start, stopEvent: events.stop),
								  removedRecordCount: counts.records,
								  removedPausedRecordCount: counts.pausedRecords,
								  removedLapCount: counts.laps,
								  removedSessionCount: counts.sessions,
								  removedTimerEventCount: counts.timerEvents,
								  removedOtherCount: counts.others,
								  addedTimerEventCount: [events.start, events.stop].compactMap { $0 }.count,
								  removedDistance: max(0, removedDistance),
								  removedDuration: max(0, operation.removedDuration())))
	}

	// MARK: - Helpers

	/// True when the last timer Event before `index` stops the timer.
	static func timerIsStopped(in messages: [AGFitMessage], before index: Int) -> Bool {
		let last = messages[..<min(index, messages.count)].lazy
			.compactMap(AGFitEvent.init)
			.last { $0.isTimer && $0.timerEventType != nil }
		return last?.timerEventType.map(AGFitPausedRecordConverter.isStop) ?? false
	}

	/// The index of the first timer Event after `index`.
	static func nextTimerEvent(in messages: [AGFitMessage], after index: Int) -> Int? {
		messages.indices.dropFirst(index + 1).first { messages[$0].isTimerEvent }
	}

	/// The stored latitude and longitude of a Record, in semicircles.
	static func position(of record: AGFitRecord) -> (latitude: Double, longitude: Double)? {
		guard let latitude = record.garmin.double(RecordMesg.positionLatFieldNum),
			  let longitude = record.garmin.double(RecordMesg.positionLongFieldNum) else {
			return nil
		}
		return (latitude, longitude)
	}
}
