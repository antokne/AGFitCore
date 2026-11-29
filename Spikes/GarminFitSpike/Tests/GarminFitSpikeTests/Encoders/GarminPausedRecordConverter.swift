//
//  GarminPausedRecordConverter.swift
//  GarminFitSpikeTests
//

import Foundation
import FITSwiftSDK

/// A spike port of the conversion steps of `AGFitPausedRecordConverter` to Garmin SDK messages.
///
/// It does the same 4 steps: convert the Paused Records, calculate the distance, shift later distances,
/// and change the timer events. It does not validate the selection and does not rebuild the summary messages.
/// The spike uses it to compare the conversion output of the two libraries.
enum GarminPausedRecordConverter {

	static let pausedMessageNumber: UInt16 = 65280

	/// Converts the Paused Records at `pausedIndices` (sorted, one pause run) to Records.
	static func convert(messages: [Mesg], pausedIndices: [Int]) throws -> [Mesg] {
		guard let firstConverted = pausedIndices.first, let lastConverted = pausedIndices.last else { return messages }
		var output = messages

		// 1 and 2: convert and calculate the distance.
		var previous = previousRecord(in: messages, before: firstConverted)
		var distance = previous.flatMap(distanceMeters) ?? 0
		let oldLastDistance = typedRecord(messages[lastConverted]).flatMap(distanceMeters)

		for index in pausedIndices {
			guard let record = typedRecord(messages[index]), messages[index].mesgNum == pausedMessageNumber else { continue }
			distance += distanceDelta(from: previous, to: record)
			try record.setDistance(distance)
			output[index] = record
			previous = record
		}

		// 3: shift the distance of every later Record and Paused Record.
		let addedDistance = oldLastDistance.map { distance - $0 } ?? 0
		if addedDistance != 0 {
			for index in (lastConverted + 1)..<output.count where isRecord(output[index]) {
				guard let record = typedRecord(output[index]), let oldDistance = distanceMeters(record) else { continue }
				try record.setDistance(oldDistance + addedDistance)
				output[index] = output[index].mesgNum == pausedMessageNumber ? pausedCopy(of: record) : record
			}
		}

		// 4: change the timer events.
		let runStart = pauseRunStart(in: messages, from: firstConverted)
		let runEnd = pauseRunEnd(in: messages, from: lastConverted)
		let stopBefore = timerEvent(in: messages, before: runStart)
		let startAfter = timerEvent(in: messages, after: runEnd)

		var removals: [Int] = []
		var insertions: [(index: Int, message: Mesg)] = []

		// The same rule as AGFitPausedRecordConverter: `stop` and `stop_all` both stop the timer.
		// A new stop event uses the type of the stop event before the pause.
		let stopType = stopBefore.flatMap { eventType(messages[$0]) }.flatMap { isStop($0) ? EventType(rawValue: $0) : nil } ?? .stop

		if firstConverted == runStart {
			if let stopBefore, let type = eventType(messages[stopBefore]), isStop(type) {
				removals.append(stopBefore)
			}
		} else if let time = timestamp(messages[firstConverted]) {
			insertions.append((firstConverted, try timerEvent(type: .start, timestamp: time, template: startAfter.map { messages[$0] })))
		}

		if lastConverted == runEnd {
			if let startAfter, eventType(messages[startAfter]) == EventType.start.rawValue {
				removals.append(startAfter)
			}
		} else if let nextPaused = messages.indices.dropFirst(lastConverted + 1).first(where: { messages[$0].mesgNum == pausedMessageNumber }),
				  let time = timestamp(messages[nextPaused]) {
			insertions.append((nextPaused, try timerEvent(type: stopType, timestamp: time, template: stopBefore.map { messages[$0] })))
		}

		var edits: [(index: Int, insert: Mesg?)] = removals.map { ($0, nil) } + insertions.map { ($0.index, $0.message) }
		edits.sort { $0.index > $1.index }
		for edit in edits {
			if let message = edit.insert {
				output.insert(message, at: edit.index)
			} else {
				output.remove(at: edit.index)
			}
		}
		return output
	}

	// MARK: - Typed access

	static func isRecord(_ mesg: Mesg) -> Bool {
		mesg.mesgNum == MesgNum.record.rawValue || mesg.mesgNum == pausedMessageNumber
	}

	/// A typed Record with the fields of a Record or a Paused Record.
	///
	/// The decoder gives a Paused Record as an unknown message with untyped fields (scale 1).
	/// This function makes Record profile fields and copies the stored values, so the typed getters work.
	///
	/// The function removes the expanded component fields first (for example `enhanced_speed` from `speed`).
	/// The new profile fields are not marked as expanded, so `removeExpandedFields()` cannot remove them later,
	/// and a save would write them.
	static func typedRecord(_ source: Mesg) -> RecordMesg? {
		guard isRecord(source) else { return nil }
		let mesg = Mesg(mesg: source)
		mesg.removeExpandedFields()
		let record = RecordMesg()
		let definition = MesgDefinition(mesg: mesg)
		for fieldDefinition in definition.fieldDefinitions {
			guard let source = mesg.getField(fieldNum: fieldDefinition.num) else { continue }
			guard let field = Factory.createField(mesgNum: MesgNum.record.rawValue, fieldNum: fieldDefinition.num) else {
				record.setField(field: source)
				continue
			}
			for index in 0..<max(Int(fieldDefinition.count), 1) {
				try? field.addRawValue(source.getRawValue(index: index))
			}
			record.setField(field: field)
		}
		for developerField in mesg.developerFields {
			record.setDeveloperField(developerField)
		}
		return record
	}

	/// A Paused Record (65280) with the fields of a typed Record.
	static func pausedCopy(of record: RecordMesg) -> Mesg {
		let paused = Factory.createDefaultMesg(mesgName: "paused_record", mesgNum: pausedMessageNumber)
		for field in record.getFields() {
			paused.setField(field: field)
		}
		for developerField in record.developerFields {
			paused.setDeveloperField(developerField)
		}
		return paused
	}

	static func distanceMeters(_ record: RecordMesg) -> Double? {
		record.getDistance()
	}

	static func timestamp(_ mesg: Mesg) -> UInt32? {
		mesg.getField(fieldNum: 253)?.getRawValue(index: 0) as? UInt32
	}

	static func eventType(_ mesg: Mesg) -> UInt8? {
		mesg.getField(fieldNum: 1)?.getRawValue(index: 0) as? UInt8
	}

	static func isStop(_ type: UInt8) -> Bool {
		type == EventType.stop.rawValue || type == EventType.stopAll.rawValue
	}

	static func isTimerEvent(_ mesg: Mesg) -> Bool {
		mesg.mesgNum == MesgNum.event.rawValue && (mesg.getField(fieldNum: 0)?.getRawValue(index: 0) as? UInt8) == Event.timer.rawValue
	}

	// MARK: - Distance (the same as AGFitPausedRecordConverter)

	static func distanceDelta(from previous: RecordMesg?, to record: RecordMesg) -> Double {
		if let from = previous.flatMap(coordinate), let to = coordinate(record) {
			return haversine(from: from, to: to)
		}
		let speed = record.getEnhancedSpeed() ?? record.getSpeed() ?? 0
		var seconds = 1.0
		if let previousTime = previous?.getTimestamp()?.timestamp, let time = record.getTimestamp()?.timestamp {
			seconds = max(0, Double(time) - Double(previousTime))
		}
		return speed * seconds
	}

	static func coordinate(_ record: RecordMesg) -> (latitude: Double, longitude: Double)? {
		guard let lat = record.getPositionLat(), let long = record.getPositionLong() else { return nil }
		let factor = 180 / 2_147_483_648.0
		return (Double(lat) * factor, Double(long) * factor)
	}

	static func haversine(from: (latitude: Double, longitude: Double), to: (latitude: Double, longitude: Double)) -> Double {
		let earthRadius = 6_371_008.8
		let lat1 = from.latitude * .pi / 180
		let lat2 = to.latitude * .pi / 180
		let deltaLat = lat2 - lat1
		let deltaLon = (to.longitude - from.longitude) * .pi / 180
		let a = sin(deltaLat / 2) * sin(deltaLat / 2) + cos(lat1) * cos(lat2) * sin(deltaLon / 2) * sin(deltaLon / 2)
		return 2 * earthRadius * atan2(sqrt(a), sqrt(1 - a))
	}

	// MARK: - Finding messages (the same as AGFitPausedRecordConverter)

	private static func previousRecord(in messages: [Mesg], before index: Int) -> RecordMesg? {
		messages[..<index].last(where: isRecord).flatMap(typedRecord)
	}

	private static func isRunBoundary(_ mesg: Mesg) -> Bool {
		switch mesg.mesgNum {
		case pausedMessageNumber: false
		case MesgNum.record.rawValue, MesgNum.lap.rawValue, MesgNum.session.rawValue, MesgNum.activity.rawValue: true
		case MesgNum.event.rawValue: isTimerEvent(mesg)
		default: false
		}
	}

	private static func pauseRunStart(in messages: [Mesg], from index: Int) -> Int {
		var start = index
		var current = index - 1
		while current >= 0, isRunBoundary(messages[current]) == false {
			if messages[current].mesgNum == pausedMessageNumber { start = current }
			current -= 1
		}
		return start
	}

	private static func pauseRunEnd(in messages: [Mesg], from index: Int) -> Int {
		var end = index
		var current = index + 1
		while current < messages.count, isRunBoundary(messages[current]) == false {
			if messages[current].mesgNum == pausedMessageNumber { end = current }
			current += 1
		}
		return end
	}

	private static func timerEvent(in messages: [Mesg], before index: Int) -> Int? {
		var current = index - 1
		while current >= 0 {
			if isTimerEvent(messages[current]) { return current }
			if isRunBoundary(messages[current]) { return nil }
			current -= 1
		}
		return nil
	}

	private static func timerEvent(in messages: [Mesg], after index: Int) -> Int? {
		var current = index + 1
		while current < messages.count {
			if isTimerEvent(messages[current]) { return current }
			if isRunBoundary(messages[current]) { return nil }
			current += 1
		}
		return nil
	}

	private static func timerEvent(type: EventType, timestamp: UInt32, template: Mesg?) throws -> Mesg {
		let event = EventMesg()
		try event.setTimestamp(DateTime(timestamp: timestamp))
		try event.setEvent(.timer)
		try event.setEventType(type)
		if let template {
			for field in template.getFields() where [253, 0, 1].contains(field.getNum()) == false {
				event.setField(field: field)
			}
		}
		return event
	}
}
