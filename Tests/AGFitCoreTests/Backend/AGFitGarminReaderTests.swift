//
//  AGFitGarminReaderTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import XCTest
@testable import AGFitCore

/// Tests the Garmin backend of `AGFitReader` (migration plan, Phase 3).
final class AGFitGarminReaderTests: XCTestCase {

	private func read(_ fixture: AGFitFixture,
					  backend: AGFitBackend,
					  keepsUnknownMessages: Bool = true,
					  filter: AGFitReadFilter = .all) throws -> [AGFitMessage] {
		let reader = AGFitReader(fileUrl: try fixture.url, keepsUnknownMessages: keepsUnknownMessages, backend: backend)
		reader.read(filter: filter)
		return reader.messages
	}

	func testBothBackendsGiveTheSameMessagesInTheSameOrder() throws {
		for fixture in AGFitFixture.allCases {
			let fork = try read(fixture, backend: .fitDataProtocol)
			let garmin = try read(fixture, backend: .garmin)
			XCTAssertEqual(garmin.map(\.globalNumber), fork.map(\.globalNumber), fixture.rawValue)
			XCTAssertTrue(garmin.allSatisfy { $0.backend == .garmin })
		}
	}

	func testFieldDescriptionsAreNotMessages() throws {
		let garmin = try read(.veloscope, backend: .garmin)
		XCTAssertFalse(garmin.contains { $0.globalNumber == 206 })
		XCTAssertTrue(garmin.contains { $0.globalNumber == 207 })
	}

	/// The decoder does not set the local message number. The reader reads it from the record header,
	/// so each message gets its own definition.
	func testEachMessageHasItsOwnDefinition() throws {
		let garmin = try read(.wahoo2022, backend: .garmin)
		for message in garmin.prefix(200) {
			let definition = try XCTUnwrap(message.garminMessage?.definition)
			XCTAssertEqual(definition.globalMessageNumber, message.globalNumber)
		}
	}

	func testRawFieldsAreTheSameAsTheFork() throws {
		let fork = try read(.wahoo2022, backend: .fitDataProtocol)
		let garmin = try read(.wahoo2022, backend: .garmin)
		for (forkMessage, garminMessage) in zip(fork, garmin) {
			XCTAssertEqual(garminMessage.fieldNumbers, forkMessage.fieldNumbers, "message \(forkMessage.globalNumber)")
			for field in forkMessage.fieldNumbers {
				XCTAssertEqual(garminMessage.rawData(for: field), forkMessage.rawData(for: field), "message \(forkMessage.globalNumber) field \(field)")
			}
		}
	}

	func testPausedRecordsHaveTheRecordFields() throws {
		let fork = try read(.elemntRoam, backend: .fitDataProtocol).compactMap(AGFitRecord.init).filter(\.isPaused)
		let garmin = try read(.elemntRoam, backend: .garmin).compactMap(AGFitRecord.init).filter(\.isPaused)
		XCTAssertGreaterThan(garmin.count, 0)
		XCTAssertEqual(garmin.count, fork.count)
		for (forkRecord, garminRecord) in zip(fork, garmin) {
			XCTAssertEqual(garminRecord.message.kind, .pausedRecord)
			XCTAssertEqual(garminRecord.timestamp, forkRecord.timestamp)
			XCTAssertEqual(garminRecord.distance?.value ?? -1, forkRecord.distance?.value ?? -1, accuracy: 0.011)
			XCTAssertEqual(garminRecord.heartRate?.value, forkRecord.heartRate?.value)
			XCTAssertEqual(garminRecord.power?.value, forkRecord.power?.value)
			XCTAssertEqual(garminRecord.message.devDataFields, forkRecord.message.devDataFields)
		}
	}

	func testUnknownMessagesAreKeptOnlyWhenAsked() throws {
		let all = try read(.elemntRoam, backend: .garmin, keepsUnknownMessages: true)
		let known = try read(.elemntRoam, backend: .garmin, keepsUnknownMessages: false)
		XCTAssertTrue(all.contains { $0.kind == .unknown })
		XCTAssertFalse(known.contains { $0.kind == .unknown })
		XCTAssertEqual(known.filter { $0.kind == .pausedRecord }.count, all.filter { $0.kind == .pausedRecord }.count)
	}

	func testSummaryFilter() throws {
		let summary = try read(.elemntRoam, backend: .garmin, filter: .summary)
		XCTAssertFalse(summary.isEmpty)
		XCTAssertTrue(summary.allSatisfy { [18, 19, 23].contains($0.globalNumber) })
	}

	func testBadCrcDoesNotStopTheRead() throws {
		var data = try Data(contentsOf: try AGFitFixture.stradale.url)
		data[data.count - 1] ^= 0xFF
		let url = FileManager.default.temporaryDirectory.appending(path: "bad-crc-\(UUID().uuidString).fit")
		try data.write(to: url)
		defer { try? FileManager.default.removeItem(at: url) }

		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true, backend: .garmin)
		reader.read()
		XCTAssertEqual(reader.messages.count, try read(.stradale, backend: .garmin).count)
	}

	func testGarminMessagesAreReadOnly() throws {
		let garmin = try read(.elemntRoam, backend: .garmin)
		XCTAssertFalse(AGFitBackend.garmin.supportsEditing)

		let pausedIndex = try XCTUnwrap(garmin.firstIndex { $0.kind == .pausedRecord })
		let result = AGFitPausedRecordConverter().validate(messages: garmin, selection: IndexSet(integer: pausedIndex))
		XCTAssertEqual(result.failureValue, .readOnlyBackend)

		let url = FileManager.default.temporaryDirectory.appending(path: "read-only-\(UUID().uuidString).fit")
		let error = AGFitWriter(fileURL: url).write(messages: garmin, fieldDescriptions: [])
		guard case .ReadOnlyBackend? = error else {
			return XCTFail("Expected ReadOnlyBackend, got \(String(describing: error))")
		}
		XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
	}
}

private extension Result {
	var failureValue: Failure? {
		if case .failure(let error) = self { return error }
		return nil
	}
}
