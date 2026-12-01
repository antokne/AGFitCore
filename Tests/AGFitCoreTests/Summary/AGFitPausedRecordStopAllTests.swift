//
//  AGFitPausedRecordStopAllTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 29/11/26.
//

import XCTest
@testable import AGFitCore

/// Tests the Paused Record conversion for a file that pauses the timer with `stop_all`, as Garmin devices do.
///
/// The ELEMNT ROAM tests in `AGFitPausedRecordConverterTests` cover files that pause with `stop`.
final class AGFitPausedRecordStopAllTests: XCTestCase {

	private let converter = AGFitPausedRecordConverter()

	/// The test activity: start, 3 Records, stop_all, 10 Paused Records, start, 3 Records.
	private var messages: [AGFitMessage] = []
	private var pausedIndices: [Int] = []

	override func setUp() {
		messages = []
		var time = 0
		func record(paused: Bool) -> AGFitMessage {
			let record = AGFitRecord(timestamp: date(time),
									 latitude: -41.29 + Double(time) * 0.0001,
									 longitude: 174.78,
									 distance: Double(time) * 10,
									 speed: paused ? 0 : 10)
			time += 1
			guard paused else { return record.message }
			return AGFitMessage(record.garmin.copy(messageNumber: AGFitMessageNumber.pausedRecord))
		}

		messages.append(.timerEvent(timestamp: date(time), type: .start))
		for _ in 0..<3 { messages.append(record(paused: false)) }
		messages.append(.timerEvent(timestamp: date(time), type: .stopAll))
		for _ in 0..<10 {
			pausedIndices.append(messages.count)
			messages.append(record(paused: true))
		}
		messages.append(.timerEvent(timestamp: date(time), type: .start))
		for _ in 0..<3 { messages.append(record(paused: false)) }
	}

	func testConvertWholeRunRemovesStopAllAndStart() throws {
		let conversion = try converter.convert(messages: messages, selection: IndexSet(pausedIndices)).get()

		XCTAssertEqual(conversion.convertedCount, 10)
		XCTAssertEqual(conversion.removedEventCount, 2)
		XCTAssertEqual(conversion.addedEventCount, 0)
		// Only the first start event stays. The timer runs to the end.
		XCTAssertEqual(timerEventTypes(conversion.messages), [.start])
		XCTAssertFalse(conversion.messages.contains { $0.kind == .pausedRecord })
	}

	func testConvertStartOfRunMovesStopAllEvent() throws {
		let selection = IndexSet(pausedIndices[0..<4])
		let nextPaused = messages[pausedIndices[4]]

		let conversion = try converter.convert(messages: messages, selection: selection).get()

		XCTAssertEqual(conversion.removedEventCount, 1)
		XCTAssertEqual(conversion.addedEventCount, 1)
		XCTAssertEqual(timerEventTypes(conversion.messages), [.start, .stopAll, .start])
		let nextIndex = try XCTUnwrap(conversion.messages.firstIndex { $0 === nextPaused })
		let stop = try XCTUnwrap(AGFitEvent(conversion.messages[nextIndex - 1]))
		XCTAssertEqual(stop.timerEventType, .stopAll)
		XCTAssertEqual(stop.timestamp, AGFitRecord(nextPaused)?.timestamp)
	}

	func testConvertEndOfRunRemovesStartAndAddsStart() throws {
		let selection = IndexSet(pausedIndices[6..<10])

		let conversion = try converter.convert(messages: messages, selection: selection).get()

		XCTAssertEqual(conversion.removedEventCount, 1)
		XCTAssertEqual(conversion.addedEventCount, 1)
		XCTAssertEqual(timerEventTypes(conversion.messages), [.start, .stopAll, .start])
	}

	func testConvertMiddleOfRunAddsStartAndStopAll() throws {
		let selection = IndexSet(pausedIndices[3..<7])

		let conversion = try converter.convert(messages: messages, selection: selection).get()

		XCTAssertEqual(conversion.removedEventCount, 0)
		XCTAssertEqual(conversion.addedEventCount, 2)
		XCTAssertEqual(timerEventTypes(conversion.messages), [.start, .stopAll, .start, .stopAll, .start])
	}

	func testIsStop() {
		XCTAssertTrue(AGFitPausedRecordConverter.isStop(.stop))
		XCTAssertTrue(AGFitPausedRecordConverter.isStop(.stopAll))
		XCTAssertFalse(AGFitPausedRecordConverter.isStop(.start))
	}

	// MARK: - Helpers

	/// FIT times start in 1989, so use a modern date.
	private func date(_ seconds: Int) -> Date {
		Date(timeIntervalSince1970: 1_700_000_000 + Double(seconds))
	}

	private func timerEventTypes(_ list: [AGFitMessage]) -> [AGFitTimerEventType] {
		list.filter(\.isTimerEvent).compactMap { AGFitEvent($0)?.timerEventType }
	}
}
