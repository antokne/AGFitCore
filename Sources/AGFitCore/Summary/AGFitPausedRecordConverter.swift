//
//  AGFitPausedRecordConverter.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 28/11/26.
//

import Foundation
import FitDataProtocol

/// Why a selection of messages cannot be converted.
public enum AGFitPausedRecordSelectionError: Error, Equatable {
	/// The selection is empty.
	case empty
	/// The selection has no Paused Record.
	case noPausedRecords
	/// The selection has a normal Record (20). Only Paused Records can be converted.
	case containsRecord(index: Int)
	/// The selection has a timer Event, so it is not inside one pause run.
	case containsTimerEvent(index: Int)
	/// The selection has a Lap, Session or Activity message.
	case containsSummaryMessage(index: Int)
	/// A Paused Record between the first and the last selected Paused Record is not selected.
	case notContiguous(index: Int)
	/// The selection covers more than one pause run.
	case moreThanOneRun

	/// A short text for the status bar.
	public var reason: String {
		switch self {
		case .empty:
			return "Select Paused Records to convert."
		case .noPausedRecords:
			return "The selection has no Paused Records."
		case .containsRecord:
			return "The selection has a Record. Select only Paused Records."
		case .containsTimerEvent:
			return "The selection has a timer event. Select Paused Records from one pause only."
		case .containsSummaryMessage:
			return "The selection has a Lap, Session or Activity message."
		case .notContiguous:
			return "Select Paused Records that are next to each other."
		case .moreThanOneRun:
			return "Select Paused Records from one pause only."
		}
	}
}

/// The result of `AGFitPausedRecordConverter.convert(messages:selection:)`.
public struct AGFitPausedRecordConversion {

	/// The new message list.
	public let messages: [FitMessage]

	/// The number of Paused Records that became Records.
	public let convertedCount: Int

	/// The distance in meters that the converted records added. Every later Record has this distance added.
	public let addedDistance: Double

	/// The number of timer events that the converter removed.
	public let removedEventCount: Int

	/// The number of timer events that the converter added.
	public let addedEventCount: Int
}

/// Converts a block of Wahoo Paused Records (65280) to Records (20).
///
/// The converter does these steps:
/// 1. It makes a Record from each selected Paused Record. All fields and developer data stay the same.
/// 2. It calculates the distance of each converted record from GPS (haversine). If a record has no position, it uses speed × time.
/// 3. It adds the new distance to every later Record.
/// 4. It changes the timer events:
///    - If the selection starts at the start of the pause, it removes the timer stop event before the pause.
///      If not, it adds a timer start event before the first converted record.
///    - If the selection ends at the end of the pause, it removes the timer start event after the pause.
///      If not, it adds a timer stop event before the next Paused Record.
///
/// Other message types inside the selection (for example Device Info or Wahoo 65285 messages) stay unchanged.
/// The converter does not change Lap, Session or Activity messages. Use `AGFitSummaryRebuilder` after the conversion.
public struct AGFitPausedRecordConverter {

	/// The mean radius of the earth in meters.
	static let earthRadius = 6_371_008.8

	public init() {}

	// MARK: - Validation

	/// Checks that the selection is one block of Paused Records inside one pause run.
	///
	/// - Parameters:
	///   - messages: All messages of the file.
	///   - selection: The indices of the selected messages.
	/// - Returns: The indices of the selected Paused Records, or the reason why the selection is not valid.
	public func validate(messages: [FitMessage], selection: IndexSet) -> Result<[Int], AGFitPausedRecordSelectionError> {
		guard selection.isEmpty == false else {
			return .failure(.empty)
		}

		for index in selection where messages.indices.contains(index) {
			switch messages[index] {
			case is PausedMessage:
				continue
			case is RecordMessage:
				return .failure(.containsRecord(index: index))
			case let event as EventMessage where event.event == .timer:
				return .failure(.containsTimerEvent(index: index))
			case is LapMessage, is SessionMessage, is ActivityMessage:
				return .failure(.containsSummaryMessage(index: index))
			default:
				continue
			}
		}

		let pausedIndices = selection.filter { messages.indices.contains($0) && messages[$0] is PausedMessage }
		guard let first = pausedIndices.first, let last = pausedIndices.last else {
			return .failure(.noPausedRecords)
		}

		for index in first...last where selection.contains(index) == false {
			switch messages[index] {
			case is PausedMessage:
				return .failure(.notContiguous(index: index))
			case is RecordMessage:
				return .failure(.moreThanOneRun)
			case let event as EventMessage where event.event == .timer:
				return .failure(.moreThanOneRun)
			case is LapMessage, is SessionMessage, is ActivityMessage:
				return .failure(.containsSummaryMessage(index: index))
			default:
				continue
			}
		}

		return .success(Array(pausedIndices))
	}

	// MARK: - Conversion

	/// Converts the selected Paused Records to Records.
	///
	/// - Parameters:
	///   - messages: All messages of the file.
	///   - selection: The indices of the selected messages. See `validate(messages:selection:)`.
	/// - Returns: The conversion, or the reason why the selection is not valid.
	public func convert(messages: [FitMessage], selection: IndexSet) -> Result<AGFitPausedRecordConversion, AGFitPausedRecordSelectionError> {
		let pausedIndices: [Int]
		switch validate(messages: messages, selection: selection) {
		case .success(let indices):
			pausedIndices = indices
		case .failure(let error):
			return .failure(error)
		}

		guard let firstConverted = pausedIndices.first, let lastConverted = pausedIndices.last else {
			return .failure(.noPausedRecords)
		}

		var output = messages

		// 1 and 2: convert and calculate the distance.
		var previous = previousRecord(in: messages, before: firstConverted)
		var distance = previous?.distance?.converted(to: .meters).value ?? 0
		let oldLastDistance = (messages[lastConverted] as? RecordMessage)?.distance?.converted(to: .meters).value

		for index in pausedIndices {
			guard let paused = messages[index] as? PausedMessage else { continue }
			let record = RecordMessage(converting: paused)
			distance += distanceDelta(from: previous, to: record)
			record.setDistance(Measurement(value: distance, unit: UnitLength.meters))
			output[index] = record
			previous = record
		}

		// 3: shift the distance of every later record.
		let addedDistance = oldLastDistance.map { distance - $0 } ?? 0
		if addedDistance != 0 {
			for index in (lastConverted + 1)..<output.count {
				guard let record = output[index] as? RecordMessage,
					  let oldDistance = record.distance?.converted(to: .meters).value else {
					continue
				}
				record.setDistance(Measurement(value: oldDistance + addedDistance, unit: UnitLength.meters))
			}
		}

		// 4: change the timer events.
		let runStart = pauseRunStart(in: messages, from: firstConverted)
		let runEnd = pauseRunEnd(in: messages, from: lastConverted)
		let stopBefore = timerEvent(in: messages, before: runStart)
		let startAfter = timerEvent(in: messages, after: runEnd)

		var removals: [Int] = []
		var insertions: [(index: Int, message: FitMessage)] = []

		// Devices pause the timer with `stop` (for example Wahoo) or `stop_all` (for example Garmin).
		// A new stop event uses the type of the stop event before the pause.
		let stopType = stopBefore.flatMap { (messages[$0] as? EventMessage)?.eventType }.flatMap { Self.isStop($0) ? $0 : nil } ?? .stop

		if firstConverted == runStart {
			if let stopBefore, let type = (messages[stopBefore] as? EventMessage)?.eventType, Self.isStop(type) {
				removals.append(stopBefore)
			}
		} else if let date = (messages[firstConverted] as? RecordMessage)?.timeStamp?.recordDate {
			let template = startAfter.flatMap { messages[$0] as? EventMessage }
			insertions.append((firstConverted, timerEvent(type: .start, date: date, template: template)))
		}

		if lastConverted == runEnd {
			if let startAfter, (messages[startAfter] as? EventMessage)?.eventType == .start {
				removals.append(startAfter)
			}
		} else if let nextPaused = nextPausedRecord(in: messages, after: lastConverted),
				  let date = (messages[nextPaused] as? RecordMessage)?.timeStamp?.recordDate {
			let template = stopBefore.flatMap { messages[$0] as? EventMessage }
			insertions.append((nextPaused, timerEvent(type: stopType, date: date, template: template)))
		}

		// Apply the insertions and removals from the end, so the indices stay correct.
		var edits: [(index: Int, insert: FitMessage?)] = removals.map { ($0, nil) } + insertions.map { ($0.index, $0.message) }
		edits.sort { $0.index > $1.index }
		for edit in edits {
			if let message = edit.insert {
				output.insert(message, at: edit.index)
			} else {
				output.remove(at: edit.index)
			}
		}

		return .success(AGFitPausedRecordConversion(messages: output,
													convertedCount: pausedIndices.count,
													addedDistance: addedDistance,
													removedEventCount: removals.count,
													addedEventCount: insertions.count))
	}

	// MARK: - Distance

	/// The distance between two records: haversine from GPS, or speed × time if a position is missing.
	func distanceDelta(from previous: RecordMessage?, to record: RecordMessage) -> Double {
		if let from = previous.flatMap(Self.coordinate), let to = Self.coordinate(record) {
			return Self.haversine(from: from, to: to)
		}
		let speed = record.speed?.converted(to: .metersPerSecond).value ?? 0
		var seconds = 1.0
		if let previousDate = previous?.timeStamp?.recordDate, let date = record.timeStamp?.recordDate {
			seconds = max(0, date.timeIntervalSince(previousDate))
		}
		return speed * seconds
	}

	static func coordinate(_ record: RecordMessage) -> (latitude: Double, longitude: Double)? {
		guard let latitude = record.position?.latitude?.converted(to: .degrees).value,
			  let longitude = record.position?.longitude?.converted(to: .degrees).value else {
			return nil
		}
		return (latitude, longitude)
	}

	/// The great-circle distance in meters.
	static func haversine(from: (latitude: Double, longitude: Double), to: (latitude: Double, longitude: Double)) -> Double {
		let lat1 = from.latitude * .pi / 180
		let lat2 = to.latitude * .pi / 180
		let deltaLat = lat2 - lat1
		let deltaLon = (to.longitude - from.longitude) * .pi / 180
		let a = sin(deltaLat / 2) * sin(deltaLat / 2) + cos(lat1) * cos(lat2) * sin(deltaLon / 2) * sin(deltaLon / 2)
		return 2 * earthRadius * atan2(sqrt(a), sqrt(1 - a))
	}

	// MARK: - Finding messages

	/// The last record (Record or Paused Record) before `index`.
	private func previousRecord(in messages: [FitMessage], before index: Int) -> RecordMessage? {
		messages[..<index].last { $0 is RecordMessage } as? RecordMessage
	}

	private func nextPausedRecord(in messages: [FitMessage], after index: Int) -> Int? {
		messages.indices.dropFirst(index + 1).first { messages[$0] is PausedMessage }
	}

	/// True for a message that ends a pause run: a normal Record, a timer Event or a summary message.
	private func isRunBoundary(_ message: FitMessage) -> Bool {
		switch message {
		case is PausedMessage:
			return false
		case is RecordMessage, is LapMessage, is SessionMessage, is ActivityMessage:
			return true
		case let event as EventMessage:
			return event.event == .timer
		default:
			return false
		}
	}

	/// The index of the first Paused Record of the run that holds `index`.
	private func pauseRunStart(in messages: [FitMessage], from index: Int) -> Int {
		var start = index
		var current = index - 1
		while current >= 0, isRunBoundary(messages[current]) == false {
			if messages[current] is PausedMessage {
				start = current
			}
			current -= 1
		}
		return start
	}

	/// The index of the last Paused Record of the run that holds `index`.
	private func pauseRunEnd(in messages: [FitMessage], from index: Int) -> Int {
		var end = index
		var current = index + 1
		while current < messages.count, isRunBoundary(messages[current]) == false {
			if messages[current] is PausedMessage {
				end = current
			}
			current += 1
		}
		return end
	}

	/// The index of the timer event just before `index`, if no record is between them.
	private func timerEvent(in messages: [FitMessage], before index: Int) -> Int? {
		var current = index - 1
		while current >= 0 {
			if let event = messages[current] as? EventMessage, event.event == .timer {
				return current
			}
			if isRunBoundary(messages[current]) {
				return nil
			}
			current -= 1
		}
		return nil
	}

	/// The index of the timer event just after `index`, if no record is between them.
	private func timerEvent(in messages: [FitMessage], after index: Int) -> Int? {
		var current = index + 1
		while current < messages.count {
			if let event = messages[current] as? EventMessage, event.event == .timer {
				return current
			}
			if isRunBoundary(messages[current]) {
				return nil
			}
			current += 1
		}
		return nil
	}

	/// True for an event type that stops the timer: `stop` or `stop_all`.
	static func isStop(_ type: EventType) -> Bool {
		type == .stop || type == .stopAll
	}

	/// Makes a timer event. It copies the other fields (for example the event group) from `template`.
	private func timerEvent(type: EventType, date: Date, template: EventMessage?) -> EventMessage {
		let event = EventMessage(timeStamp: FitTime(date: date), event: .timer, eventType: type)
		if let template {
			event.copyFields(from: template, excluding: [253, 0, 1])
		}
		return event
	}
}
