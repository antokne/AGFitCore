//
//  AGFitPausedRecordStopAllTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 29/11/26.
//

import XCTest
import FitDataProtocol
@testable import AGFitCore

/// Tests the Paused Record conversion for a file that pauses the timer with `stop_all`, as Garmin devices do.
///
/// The ELEMNT ROAM tests in `AGFitPausedRecordConverterTests` cover files that pause with `stop`.
final class AGFitPausedRecordStopAllTests: XCTestCase {

	private let converter = AGFitPausedRecordConverter()

	/// The test activity: start, 3 Records, stop_all, 10 Paused Records, start, 3 Records.
	private var messages: [FitMessage] = []
	private var pausedIndices: [Int] = []

	override func setUp() {
		messages = []
		var time = 0
		func record(paused: Bool) -> RecordMessage {
			let record = RecordMessage(timeStamp: fitTime(time),
									   position: Position(latitude: Measurement(value: -41.29 + Double(time) * 0.0001, unit: UnitAngle.degrees),
														  longitude: Measurement(value: 174.78, unit: UnitAngle.degrees)),
									   distance: Measurement(value: Double(time) * 10, unit: UnitLength.meters),
									   speed: Measurement(value: paused ? 0 : 10, unit: UnitSpeed.metersPerSecond))
			time += 1
			return paused ? PausedMessage(converting: record) : record
		}

		messages.append(EventMessage(timeStamp: fitTime(time), event: .timer, eventType: .start))
		for _ in 0..<3 { messages.append(record(paused: false)) }
		messages.append(EventMessage(timeStamp: fitTime(time), event: .timer, eventType: .stopAll))
		for _ in 0..<10 {
			pausedIndices.append(messages.count)
			messages.append(record(paused: true))
		}
		messages.append(EventMessage(timeStamp: fitTime(time), event: .timer, eventType: .start))
		for _ in 0..<3 { messages.append(record(paused: false)) }
	}

	func testConvertWholeRunRemovesStopAllAndStart() throws {
		let conversion = try converter.convert(messages: messages.map(AGFitMessage.init), selection: IndexSet(pausedIndices)).get()

		XCTAssertEqual(conversion.convertedCount, 10)
		XCTAssertEqual(conversion.removedEventCount, 2)
		XCTAssertEqual(conversion.addedEventCount, 0)
		// Only the first start event stays. The timer runs to the end.
		XCTAssertEqual(timerEventTypes(conversion.fitMessages), [.start])
		XCTAssertFalse(conversion.fitMessages.contains { $0 is PausedMessage })
	}

	func testConvertStartOfRunMovesStopAllEvent() throws {
		let selection = IndexSet(pausedIndices[0..<4])
		let nextPaused = messages[pausedIndices[4]]

		let conversion = try converter.convert(messages: messages.map(AGFitMessage.init), selection: selection).get()

		XCTAssertEqual(conversion.removedEventCount, 1)
		XCTAssertEqual(conversion.addedEventCount, 1)
		XCTAssertEqual(timerEventTypes(conversion.fitMessages), [.start, .stopAll, .start])
		let nextIndex = try XCTUnwrap(conversion.fitMessages.firstIndex { $0 === nextPaused })
		let stop = try XCTUnwrap(conversion.fitMessages[nextIndex - 1] as? EventMessage)
		XCTAssertEqual(stop.eventType, .stopAll)
		XCTAssertEqual(stop.timeStamp?.recordDate, (nextPaused as? RecordMessage)?.timeStamp?.recordDate)
	}

	func testConvertEndOfRunRemovesStartAndAddsStart() throws {
		let selection = IndexSet(pausedIndices[6..<10])

		let conversion = try converter.convert(messages: messages.map(AGFitMessage.init), selection: selection).get()

		XCTAssertEqual(conversion.removedEventCount, 1)
		XCTAssertEqual(conversion.addedEventCount, 1)
		XCTAssertEqual(timerEventTypes(conversion.fitMessages), [.start, .stopAll, .start])
	}

	func testConvertMiddleOfRunAddsStartAndStopAll() throws {
		let selection = IndexSet(pausedIndices[3..<7])

		let conversion = try converter.convert(messages: messages.map(AGFitMessage.init), selection: selection).get()

		XCTAssertEqual(conversion.removedEventCount, 0)
		XCTAssertEqual(conversion.addedEventCount, 2)
		XCTAssertEqual(timerEventTypes(conversion.fitMessages), [.start, .stopAll, .start, .stopAll, .start])
	}

	func testIsStop() {
		XCTAssertTrue(AGFitPausedRecordConverter.isStop(.stop))
		XCTAssertTrue(AGFitPausedRecordConverter.isStop(.stopAll))
		XCTAssertFalse(AGFitPausedRecordConverter.isStop(.start))
	}

	// MARK: - Helpers

	/// FIT times start in 1989, so use a modern date.
	private func fitTime(_ seconds: Int) -> FitTime {
		FitTime(date: Date(timeIntervalSince1970: 1_700_000_000 + Double(seconds)))
	}

	private func timerEventTypes(_ list: [FitMessage]) -> [EventType] {
		list.compactMap { ($0 as? EventMessage).flatMap { $0.event == .timer ? $0.eventType : nil } }
	}
}
