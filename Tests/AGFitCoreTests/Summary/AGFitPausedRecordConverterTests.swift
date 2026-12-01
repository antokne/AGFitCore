//
//  AGFitPausedRecordConverterTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 28/11/26.
//

import XCTest
import FitDataProtocol
@testable import AGFitCore

/// Tests the Paused Record conversion with the pause runs of the ELEMNT ROAM file.
final class AGFitPausedRecordConverterTests: XCTestCase {

	private let converter = AGFitPausedRecordConverter()
	private var messages: [FitMessage] = []
	/// The same messages as `messages`, for the converter.
	private var modelMessages: [AGFitMessage] = []
	private var fieldDescriptions: [FieldDescriptionMessage] = []

	/// Each pause run as (first Paused Record index, last Paused Record index).
	private var runs: [(start: Int, end: Int)] = []

	override func setUpWithError() throws {
		let url = try XCTUnwrap(URL.fitURL(name: AGFitRoundTripTests.elemntFileName, ext: "fit"))
		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true)
		reader.read()
		messages = reader.fitMessages
		modelMessages = reader.messages
		fieldDescriptions = reader.fieldDescriptions
		runs = Self.pauseRuns(in: messages)
	}

	/// The largest pause run: 1,522 Paused Records with other messages between them.
	private var bigRun: (start: Int, end: Int) {
		runs.max { pausedCount($0) < pausedCount($1) }!
	}

	// MARK: - Validation

	func testFileHasExpectedPauseRuns() {
		XCTAssertGreaterThanOrEqual(runs.count, 10)
		XCTAssertEqual(pausedCount(bigRun), 1_522)
	}

	func testValidateWholeRunWithOtherMessagesInside() throws {
		let selection = IndexSet(integersIn: bigRun.start...bigRun.end)
		XCTAssertTrue(selection.contains { (messages[$0] is RecordMessage) == false }, "The run has other messages inside")
		let paused = try converter.validate(messages: modelMessages, selection: selection).get()
		XCTAssertEqual(paused.count, 1_522)
	}

	func testValidateRejectsEmptySelection() {
		XCTAssertEqual(validationError(IndexSet()), .empty)
	}

	func testValidateRejectsNormalRecord() {
		let record = bigRun.end + 1 + (messages[(bigRun.end + 1)...].firstIndex { type(of: $0) == RecordMessage.self }! - bigRun.end - 1)
		XCTAssertEqual(validationError(IndexSet([bigRun.end, record])), .containsRecord(index: record))
	}

	func testValidateRejectsTimerEvent() throws {
		let event = try XCTUnwrap(messages[..<bigRun.start].lastIndex { ($0 as? EventMessage)?.event == .timer })
		XCTAssertEqual(validationError(IndexSet([event, bigRun.start])), .containsTimerEvent(index: event))
	}

	func testValidateRejectsGap() {
		let pausedInRun = (bigRun.start...bigRun.end).filter { messages[$0] is PausedMessage }
		let selection = IndexSet([pausedInRun[0], pausedInRun[2]])
		XCTAssertEqual(validationError(selection), .notContiguous(index: pausedInRun[1]))
	}

	func testValidateRejectsTwoRuns() {
		let selection = IndexSet([runs[0].end, runs[1].start])
		XCTAssertEqual(validationError(selection), .moreThanOneRun)
	}

	func testValidateRejectsSelectionWithoutPausedRecords() throws {
		let other = try XCTUnwrap((bigRun.start...bigRun.end).first { (messages[$0] is RecordMessage) == false })
		XCTAssertEqual(validationError(IndexSet([other])), .noPausedRecords)
	}

	// MARK: - Conversion

	func testConvertWholeRun() throws {
		let selection = IndexSet(integersIn: bigRun.start...bigRun.end)
		let firstAfter = try XCTUnwrap(messages[(bigRun.end + 1)...].first { type(of: $0) == RecordMessage.self } as? RecordMessage)
		let firstAfterDistance = try XCTUnwrap(firstAfter.distance?.value)
		let timerEventsBefore = timerEventCount(messages)

		let conversion = try converter.convert(messages: modelMessages, selection: selection).get()

		XCTAssertEqual(conversion.convertedCount, 1_522)
		XCTAssertEqual(conversion.removedEventCount, 2)
		XCTAssertEqual(conversion.addedEventCount, 0)
		XCTAssertEqual(timerEventCount(conversion.fitMessages), timerEventsBefore - 2)
		XCTAssertEqual(conversion.fitMessages.count, messages.count - 2)
		XCTAssertEqual(conversion.fitMessages.filter { $0 is PausedMessage }.count,
					   messages.filter { $0 is PausedMessage }.count - 1_522)

		print("Converted big run: added distance \(conversion.addedDistance) m")
		// About 25 minutes at about 7.5 m/s.
		XCTAssertGreaterThan(conversion.addedDistance, 8_000)
		XCTAssertLessThan(conversion.addedDistance, 14_000)

		// Later records have the added distance.
		XCTAssertEqual(try XCTUnwrap(firstAfter.distance?.value), firstAfterDistance + conversion.addedDistance, accuracy: 0.02)

		// Distance never goes down.
		let distances = conversion.fitMessages.compactMap { ($0 as? RecordMessage)?.distance?.value }
		XCTAssertTrue(zip(distances, distances.dropFirst()).allSatisfy { $0 <= $1 + 0.01 })

		// Other messages inside the run stay the same objects.
		for index in selection where (messages[index] is RecordMessage) == false {
			XCTAssertTrue(conversion.fitMessages.contains { $0 === messages[index] })
		}
	}

	func testConvertStartOfRunMovesStopEvent() throws {
		let pausedInRun = (bigRun.start...bigRun.end).filter { messages[$0] is PausedMessage }
		let selection = IndexSet(integersIn: pausedInRun[0]...pausedInRun[99])
		let nextPaused = try XCTUnwrap(messages[pausedInRun[100]] as? RecordMessage)

		let conversion = try converter.convert(messages: modelMessages, selection: selection).get()

		XCTAssertEqual(conversion.convertedCount, 100)
		XCTAssertEqual(conversion.removedEventCount, 1)
		XCTAssertEqual(conversion.addedEventCount, 1)
		let nextIndex = try XCTUnwrap(conversion.fitMessages.firstIndex { $0 === nextPaused })
		let stop = try XCTUnwrap(conversion.fitMessages[nextIndex - 1] as? EventMessage)
		XCTAssertEqual(stop.event, .timer)
		XCTAssertEqual(stop.eventType, .stop)
		XCTAssertEqual(stop.timeStamp?.recordDate, nextPaused.timeStamp?.recordDate)
	}

	func testConvertMiddleOfRunAddsStartAndStopEvents() throws {
		let pausedInRun = (bigRun.start...bigRun.end).filter { messages[$0] is PausedMessage }
		let selection = IndexSet(integersIn: pausedInRun[200]...pausedInRun[299])
		let first = try XCTUnwrap(messages[pausedInRun[200]] as? RecordMessage)

		let conversion = try converter.convert(messages: modelMessages, selection: selection).get()

		XCTAssertEqual(conversion.convertedCount, 100)
		XCTAssertEqual(conversion.removedEventCount, 0)
		XCTAssertEqual(conversion.addedEventCount, 2)
		XCTAssertEqual(timerEventCount(conversion.fitMessages), timerEventCount(messages) + 2)

		let startIndex = try XCTUnwrap(conversion.fitMessages.firstIndex {
			($0 as? EventMessage)?.eventType == .start && ($0 as? EventMessage)?.timeStamp?.recordDate == first.timeStamp?.recordDate
		})
		XCTAssertTrue(type(of: conversion.fitMessages[startIndex + 1]) == RecordMessage.self)
	}

	/// Convert the big run, rebuild the summary messages, save and load again.
	func testConvertThenRebuildUpdatesLapAndSession() throws {
		let originalLap = try XCTUnwrap(messages.first { $0 is LapMessage } as? LapMessage)
		let originalTimer = try XCTUnwrap(originalLap.totalTimerTime?.value)
		let originalElapsed = try XCTUnwrap(originalLap.totalElapsedTime?.value)
		let originalDistance = try XCTUnwrap(originalLap.totalDistance?.value)

		let conversion = try converter.convert(messages: modelMessages,
											   selection: IndexSet(integersIn: bigRun.start...bigRun.end)).get()
		let rebuild = AGFitSummaryRebuilder().rebuild(messages: conversion.messages)

		let url = try XCTUnwrap(URL.tempFitFile())
		defer { try? FileManager.default.removeItem(at: url) }
		XCTAssertNil(AGFitWriter(fileURL: url).write(messages: rebuild.messages.fitMessages, fieldDescriptions: fieldDescriptions))
		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true)
		reader.read()

		let lap = try XCTUnwrap(reader.fitMessages.first { $0 is LapMessage } as? LapMessage)
		XCTAssertEqual(try XCTUnwrap(lap.totalTimerTime?.value), originalTimer + 1_522, accuracy: 1)
		XCTAssertEqual(try XCTUnwrap(lap.totalElapsedTime?.value), originalElapsed, accuracy: 1)
		XCTAssertEqual(try XCTUnwrap(lap.totalDistance?.value), originalDistance + conversion.addedDistance, accuracy: 1)

		let session = try XCTUnwrap(reader.fitMessages.first { $0 is SessionMessage } as? SessionMessage)
		XCTAssertEqual(try XCTUnwrap(session.totalTimerTime?.value), originalTimer + 1_522, accuracy: 1)
		XCTAssertEqual(try XCTUnwrap(session.totalDistance?.value), originalDistance + conversion.addedDistance, accuracy: 1)

		XCTAssertEqual(reader.fitMessages.filter { $0 is PausedMessage }.count, messages.filter { $0 is PausedMessage }.count - 1_522)

		// No record has more than 444 W, but ELEMNT recorded 456 W. A conversion only adds records, so the maximum stays.
		XCTAssertEqual(originalLap.maximumPower?.value, 456)
		XCTAssertEqual(lap.maximumPower?.value, 456)
		XCTAssertEqual(session.maximumPower?.value, 456)
		XCTAssertEqual(rebuild.reports.first { $0.messageNumber == 19 }?.keptOriginalMaximumFields, [20])
		XCTAssertEqual(rebuild.reports.first { $0.messageNumber == 18 }?.keptOriginalMaximumFields, [21])
		// The converted run has a higher max speed and max heart rate, so those are recalculated values.
		XCTAssertGreaterThan(try XCTUnwrap(lap.maximumSpeed?.value), try XCTUnwrap(originalLap.maximumSpeed?.value))
		XCTAssertEqual(reader.fieldDescriptions.count, fieldDescriptions.count)
	}

	// MARK: - Distance

	func testHaversineOneDegreeOfLatitude() {
		let distance = AGFitPausedRecordConverter.haversine(from: (0, 0), to: (1, 0))
		XCTAssertEqual(distance, 111_195, accuracy: 10)
	}

	func testDistanceDeltaUsesSpeedWithoutPosition() {
		// FIT times start in 1989, so use a modern date.
		let previous = AGFitRecord(RecordMessage(timeStamp: FitTime(date: Date(timeIntervalSince1970: 1_700_000_000))))
		let record = AGFitRecord(RecordMessage(timeStamp: FitTime(date: Date(timeIntervalSince1970: 1_700_000_002)),
											   speed: Measurement(value: 5, unit: UnitSpeed.metersPerSecond)))
		XCTAssertEqual(converter.distanceDelta(from: previous, to: record), 10, accuracy: 0.001)
	}

	// MARK: - Helpers

	private func validationError(_ selection: IndexSet) -> AGFitPausedRecordSelectionError? {
		if case .failure(let error) = converter.validate(messages: modelMessages, selection: selection) {
			return error
		}
		return nil
	}

	private func pausedCount(_ run: (start: Int, end: Int)) -> Int {
		(run.start...run.end).filter { messages[$0] is PausedMessage }.count
	}

	private func timerEventCount(_ list: [FitMessage]) -> Int {
		list.filter { ($0 as? EventMessage)?.event == .timer }.count
	}

	/// Finds each pause run. A run ends at a normal Record, a timer Event or a summary message.
	/// The runs of Paused Records: each run ends at a Record, Lap, Session, Activity or timer Event message.
	static func pauseRuns(in messages: [AGFitMessage]) -> [(start: Int, end: Int)] {
		var runs: [(start: Int, end: Int)] = []
		var current: (start: Int, end: Int)?
		for (index, message) in messages.enumerated() {
			switch message.kind {
			case .pausedRecord:
				current = (current?.start ?? index, index)
			case .record, .lap, .session, .activity:
				if let run = current { runs.append(run) }
				current = nil
			case .event where message.isTimerEvent:
				if let run = current { runs.append(run) }
				current = nil
			default:
				continue
			}
		}
		if let run = current { runs.append(run) }
		return runs
	}

	static func pauseRuns(in messages: [FitMessage]) -> [(start: Int, end: Int)] {
		var runs: [(start: Int, end: Int)] = []
		var current: (start: Int, end: Int)?
		for (index, message) in messages.enumerated() {
			switch message {
			case is PausedMessage:
				current = (current?.start ?? index, index)
			case is RecordMessage, is LapMessage, is SessionMessage, is ActivityMessage:
				if let run = current { runs.append(run) }
				current = nil
			case let event as EventMessage where event.event == .timer:
				if let run = current { runs.append(run) }
				current = nil
			default:
				continue
			}
		}
		if let run = current { runs.append(run) }
		return runs
	}
}
