//
//  AGFitGarminReaderTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import XCTest
@testable import AGFitCore

/// Tests `AGFitReader` and `AGFitGarminReader`, the Garmin FIT SDK decoder.
final class AGFitGarminReaderTests: XCTestCase {

	private func read(_ fixture: AGFitFixture,
					  keepsUnknownMessages: Bool = true,
					  filter: AGFitReadFilter = .all) throws -> [AGFitMessage] {
		let reader = AGFitReader(fileUrl: try fixture.url, keepsUnknownMessages: keepsUnknownMessages)
		reader.read(filter: filter)
		return reader.messages
	}

	func testFieldDescriptionsAreNotMessages() throws {
		let reader = AGFitReader(fileUrl: try AGFitFixture.veloscope.url, keepsUnknownMessages: true)
		reader.read()
		XCTAssertFalse(reader.messages.contains { $0.globalNumber == 206 })
		XCTAssertTrue(reader.messages.contains { $0.globalNumber == 207 })
		XCTAssertFalse(reader.fieldDescriptions.isEmpty)
	}

	/// The decoder does not set the local message number. The reader reads it from the record header,
	/// so each message gets its own definition.
	func testEachMessageHasItsOwnDefinition() throws {
		let messages = try read(.wahoo2022)
		for message in messages.prefix(200) {
			let definition = try XCTUnwrap(message.garminMessage.definition)
			XCTAssertEqual(definition.globalMessageNumber, message.globalNumber)
		}
	}

	/// A Paused Record (65280) has the Record fields and the developer fields.
	func testPausedRecordsHaveTheRecordFields() throws {
		let paused = try read(.elemntRoam).compactMap(AGFitRecord.init).filter(\.isPaused)
		XCTAssertEqual(paused.count, 1_722)
		XCTAssertTrue(paused.allSatisfy { $0.message.kind == .pausedRecord && $0.timestamp != nil })
		XCTAssertTrue(paused.contains { $0.distance != nil })
		XCTAssertTrue(paused.contains { $0.heartRate != nil })
	}

	func testUnknownMessagesAreKeptOnlyWhenAsked() throws {
		let all = try read(.elemntRoam, keepsUnknownMessages: true)
		let known = try read(.elemntRoam, keepsUnknownMessages: false)
		XCTAssertTrue(all.contains { $0.kind == .unknown })
		XCTAssertFalse(known.contains { $0.kind == .unknown })
		XCTAssertEqual(known.filter { $0.kind == .pausedRecord }.count, all.filter { $0.kind == .pausedRecord }.count)
	}

	func testSummaryFilter() throws {
		let summary = try read(.elemntRoam, filter: .summary)
		XCTAssertFalse(summary.isEmpty)
		XCTAssertTrue(summary.allSatisfy { [18, 19, 23].contains($0.globalNumber) })
	}

	func testRecordsFilter() throws {
		let records = try read(.elemntRoam, filter: .records)
		XCTAssertFalse(records.isEmpty)
		XCTAssertTrue(records.allSatisfy { $0.globalNumber == 20 })
	}

	func testBadCrcDoesNotStopTheRead() throws {
		var data = try Data(contentsOf: try AGFitFixture.stradale.url)
		data[data.count - 1] ^= 0xFF
		let url = FileManager.default.temporaryDirectory.appending(path: "bad-crc-\(UUID().uuidString).fit")
		try data.write(to: url)
		defer { try? FileManager.default.removeItem(at: url) }

		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true)
		reader.read()
		XCTAssertNil(reader.error)
		XCTAssertEqual(reader.messages.count, try read(.stradale).count)
	}
}
