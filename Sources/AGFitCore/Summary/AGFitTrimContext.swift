//
//  AGFitTrimContext.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 2/12/26.
//

import Foundation
import FITSwiftSDK

/// The fixed values of one trim, and the steps that use them.
///
/// `AGFitTrimmer.trim(messages:keepStart:keepEnd:)` chains the steps. The step numbers are the numbers
/// in the `AGFitTrimmer` description.
///
/// The context does not change. A step that decides which messages stay takes a keep mask
/// (one value for each message, true when the trim keeps it) and returns a new mask.
/// Only `rebaseDistance()` and `setSummaryTimes(keep:)` change messages. They change them in place.
struct AGFitTrimContext {

	let messages: [AGFitMessage]

	/// The kept message indices, from the first kept Record to the last kept Record.
	let range: ClosedRange<Int>

	/// The indices of the first and the last Record of the file.
	let firstRecord: Int
	let lastRecord: Int

	let startRecord: AGFitRecord
	let startDate: Date
	let endDate: Date

	let trimsStart: Bool
	let trimsEnd: Bool

	/// The indices outside this range are cut. A side that is not trimmed is not cut.
	let cut: ClosedRange<Int>

	/// Nil when the range does not start and end with a Record that has a timestamp.
	init?(messages: [AGFitMessage], range: ClosedRange<Int>) {
		guard let firstRecord = messages.firstIndex(where: { $0.kind == .record }),
			  let lastRecord = messages.lastIndex(where: { $0.kind == .record }),
			  let startRecord = AGFitRecord(messages[range.lowerBound]),
			  let startDate = startRecord.timestamp,
			  let endDate = AGFitRecord(messages[range.upperBound])?.timestamp else {
			return nil
		}
		self.messages = messages
		self.range = range
		self.firstRecord = firstRecord
		self.lastRecord = lastRecord
		self.startRecord = startRecord
		self.startDate = startDate
		self.endDate = endDate
		trimsStart = range.lowerBound > firstRecord
		trimsEnd = range.upperBound < lastRecord
		cut = (trimsStart ? range.lowerBound : 0)...(trimsEnd ? range.upperBound : messages.count - 1)
	}

	// MARK: - Steps 1, 3 and 4: which messages stay

	/// Steps 1, 3 and 4: the first keep mask, for Records, Paused Records, timer Events and other messages.
	/// It keeps all Laps, Sessions and the Activity. `keepingLapsAndSessionsWithRecords(_:)` decides for them.
	func initialKeepMask() -> [Bool] {
		messages.enumerated().map { index, message in
			switch message.kind {
			case .record, .pausedRecord:
				return cut.contains(index)
			case .lap, .session, .activity:
				return true
			case _ where message.isTimerEvent:
				return cut.contains(index)
			default:
				return keepsOther(message, index: index)
			}
		}
	}

	/// Step 4 for one message that is not a Record, a timer Event or a summary message.
	private func keepsOther(_ message: AGFitMessage, index: Int) -> Bool {
		if AGFitTrimmer.setupMessageNumbers.contains(message.globalNumber) {
			return true
		}
		guard let date = message.garminMessage.date(AGFitTrimmer.timestampFieldNumber) else {
			// No timestamp. Zones, workouts and settings are setup data, so they stay.
			// Unknown (manufacturer) messages and HRV can be samples, so between Records they stay only in the kept range.
			guard message.kind == .unknown || message.globalNumber == MesgNum.hrv.rawValue else {
				return true
			}
			return index < firstRecord || index > lastRecord || cut.contains(index)
		}
		if trimsEnd, date > endDate {
			return false
		}
		if message.kind == .deviceInfo {
			return true
		}
		return trimsStart == false || date >= startDate
	}

	// MARK: - Step 3: timer Events at the trim points

	/// Step 3: the new timer Events at the trim points, and the start Event to delete.
	func timerEvents() -> AGFitTrimTimerEvents {
		var start: AGFitMessage?
		var deletedResume: Int?
		if trimsStart {
			let template = messages[..<range.lowerBound].lazy
				.compactMap(AGFitEvent.init)
				.first { $0.isTimer && $0.timerEventType == .start }
			start = AGFitEvent.timer(type: .start, date: startDate, template: template).message
			if AGFitTrimmer.timerIsStopped(in: messages, before: range.lowerBound),
			   let resume = AGFitTrimmer.nextTimerEvent(in: messages, after: range.lowerBound),
			   AGFitEvent(messages[resume])?.timerEventType == .start {
				deletedResume = resume
			}
		}

		var stop: AGFitMessage?
		if trimsEnd, AGFitTrimmer.timerIsStopped(in: messages, before: range.upperBound + 1) == false {
			let lastStop = messages[(range.upperBound + 1)...].lazy
				.compactMap(AGFitEvent.init)
				.filter { $0.isTimer && $0.timerEventType.map(AGFitPausedRecordConverter.isStop) == true }
				.last
			stop = AGFitEvent.timer(type: lastStop?.timerEventType ?? .stopAll, date: endDate, template: lastStop).message
		}
		return AGFitTrimTimerEvents(start: start, stop: stop, deletedResume: deletedResume)
	}

	/// Step 3: the keep mask without the start Event that `events` deletes.
	func removingDeletedResume(of events: AGFitTrimTimerEvents, from keep: [Bool]) -> [Bool] {
		guard let resume = events.deletedResume else { return keep }
		var result = keep
		result[resume] = false
		return result
	}

	// MARK: - Step 5: Laps and Sessions with no kept Record

	/// Step 5: the keep mask without the Laps and Sessions that have no kept Record in `keep`.
	func keepingLapsAndSessionsWithRecords(_ keep: [Bool]) -> [Bool] {
		var result = keep
		var lapRecords = 0
		var sessionRecords = 0
		for (index, message) in messages.enumerated() {
			switch message.kind {
			case .record where keep[index]:
				lapRecords += 1
				sessionRecords += 1
			case .lap:
				result[index] = lapRecords > 0
				lapRecords = 0
			case .session:
				result[index] = sessionRecords > 0
				sessionRecords = 0
			default:
				continue
			}
		}
		return result
	}

	// MARK: - Step 2: distance

	/// The Record distance in meters in the deleted parts. Call it before `rebaseDistance()`.
	func removedDistance() -> Double {
		var removed = 0.0
		// The first Record can have no distance. It is at 0 m.
		if let start = meters(range.lowerBound) {
			removed += start - (meters(firstRecord) ?? 0)
		}
		if let end = meters(range.upperBound), let last = meters(lastRecord) {
			removed += last - end
		}
		return max(0, removed)
	}

	/// Step 2: subtracts the distance of the first kept Record from each kept Record and Paused Record.
	///
	/// This step changes the Records in place.
	func rebaseDistance() {
		guard trimsStart, let base = startRecord.distance?.converted(to: .meters).value, base != 0 else {
			return
		}
		for index in range where messages[index].kind == .record || messages[index].kind == .pausedRecord {
			guard let record = AGFitRecord(messages[index]),
				  let distance = record.distance?.converted(to: .meters).value else {
				continue
			}
			record.setDistance(Measurement(value: max(0, distance - base), unit: UnitLength.meters))
		}
	}

	private func meters(_ index: Int) -> Double? {
		AGFitRecord(messages[index])?.distance?.converted(to: .meters).value
	}

	/// The time in seconds in the deleted parts, with pauses.
	func removedDuration() -> TimeInterval {
		let firstDate = AGFitRecord(messages[firstRecord])?.timestamp ?? startDate
		let lastDate = AGFitRecord(messages[lastRecord])?.timestamp ?? endDate
		return max(0, startDate.timeIntervalSince(firstDate) + lastDate.timeIntervalSince(endDate))
	}

	// MARK: - Step 6: summary times

	/// Step 6 for the Laps, Sessions and Activity that `keep` keeps.
	///
	/// This step changes the summary messages in place.
	func setSummaryTimes(keep: [Bool]) {
		setTimes(of: kept(.lap, keep: keep),
				 endPositionFields: (LapMesg.endPositionLatFieldNum, LapMesg.endPositionLongFieldNum))
		setTimes(of: kept(.session, keep: keep),
				 endPositionFields: (SessionMesg.endPositionLatFieldNum, SessionMesg.endPositionLongFieldNum))
		if trimsEnd {
			for message in messages where message.kind == .activity {
				message.garminMessage.setDate(ActivityMesg.timestampFieldNum, endDate)
			}
		}
	}

	private func kept(_ kind: AGFitMessageKind, keep: [Bool]) -> [AGFitMessage] {
		messages.indices.filter { keep[$0] && messages[$0].kind == kind }.map { messages[$0] }
	}

	/// The position of the last kept Record that has one, in semicircles.
	private var lastPosition: (latitude: Double, longitude: Double)? {
		messages[range].reversed().lazy
			.filter { $0.kind == .record }
			.compactMap(AGFitRecord.init)
			.compactMap(AGFitTrimmer.position)
			.first
	}

	/// Step 6 for the kept Laps or the kept Sessions, in file order.
	private func setTimes(of summaries: [AGFitMessage], endPositionFields: (latitude: UInt8, longitude: UInt8)) {
		if trimsStart, let first = summaries.first {
			// Start time is field 2 in Lap and Session.
			first.garminMessage.setDate(LapMesg.startTimeFieldNum, startDate)
		}
		if trimsEnd, let last = summaries.last {
			last.garminMessage.setDate(AGFitTrimmer.timestampFieldNumber, endDate)
			// Change the end position only when the message has it.
			if let position = lastPosition, last.rawData(for: endPositionFields.latitude) != nil {
				last.garminMessage.setValue(endPositionFields.latitude, Int32(position.latitude))
				last.garminMessage.setValue(endPositionFields.longitude, Int32(position.longitude))
			}
		}
		for (number, message) in summaries.enumerated()
		where message.rawData(for: AGFitTrimmer.messageIndexFieldNumber) != nil {
			message.garminMessage.setValue(AGFitTrimmer.messageIndexFieldNumber, UInt16(clamping: number))
		}
	}

	// MARK: - Output

	/// The messages that `keep` keeps, with the new timer Events at the trim points.
	func output(keep: [Bool], events: AGFitTrimTimerEvents) -> [AGFitMessage] {
		var output: [AGFitMessage] = []
		output.reserveCapacity(messages.count + events.addedCount)
		for (index, message) in messages.enumerated() {
			if index == range.lowerBound, let start = events.start {
				output.append(start)
			}
			if keep[index] {
				output.append(message)
			}
			if index == range.upperBound, let stop = events.stop {
				output.append(stop)
			}
		}
		return output
	}

	/// The deleted messages, by type.
	func removedCounts(keep: [Bool]) -> AGFitTrimCounts {
		AGFitTrimCounts(messages.indices.filter { keep[$0] == false }.map { messages[$0] })
	}
}
