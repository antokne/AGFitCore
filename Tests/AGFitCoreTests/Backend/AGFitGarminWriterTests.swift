//
//  AGFitGarminWriterTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import XCTest
import FITSwiftSDK
@testable import AGFitCore

/// Tests the Garmin backend of `AGFitWriter` (migration plan, Phase 4).
final class AGFitGarminWriterTests: XCTestCase {

	private var tempURLs: [URL] = []

	override func tearDown() {
		for url in tempURLs {
			try? FileManager.default.removeItem(at: url)
		}
		tempURLs = []
	}

	// MARK: - Round trip

	/// Read, save and read again with the Garmin backend. Each message has the same fields with the same stored values.
	func testRoundTripKeepsAllMessagesAndFields() throws {
		for fixture in AGFitFixture.allCases {
			let original = try fixture.read(backend: .garmin)
			let saved = try read(try save(original), backend: .garmin)

			let expected = Self.inWriterOrder(original.messages)
			XCTAssertEqual(saved.messages.map(\.globalNumber), expected.map(\.globalNumber), fixture.rawValue)
			XCTAssertEqual(saved.garminFieldDescriptions.count, original.garminFieldDescriptions.count, fixture.rawValue)

			var differences: [String] = []
			for (index, (old, new)) in zip(expected, saved.messages).enumerated() {
				differences += Self.differences(old, new, label: "\(fixture.rawValue) #\(index) message \(old.globalNumber)")
			}
			XCTAssertTrue(differences.isEmpty, "\(differences.count) differences:\n" + differences.prefix(20).joined(separator: "\n"))
		}
	}

	/// A file that the Garmin backend saves reads the same with the fork as the original file.
	func testSavedFileReadsTheSameWithTheFork() throws {
		for fixture in AGFitFixture.allCases {
			let garmin = try fixture.read(backend: .garmin)
			let original = try fixture.read(backend: .fitDataProtocol)
			let saved = try read(try save(garmin), backend: .fitDataProtocol)

			let expected = Self.inWriterOrder(original.messages)
			XCTAssertEqual(saved.messages.map(\.globalNumber), expected.map(\.globalNumber), fixture.rawValue)
			var differences: [String] = []
			for (index, (old, new)) in zip(expected, saved.messages).enumerated() {
				let label = "\(fixture.rawValue) #\(index) \(old.name)"
				if old.summary != new.summary, Self.isForkBigEndianDefect(old: old, newSummary: new.summary) == false {
					differences.append("\(label) summary:\n  \(old.summary)\n  \(new.summary)")
				}
				if old.devDataFields != new.devDataFields {
					differences.append("\(label) developer fields:\n  \(old.devDataFields)\n  \(new.devDataFields)")
				}
			}
			XCTAssertTrue(differences.isEmpty, "\(differences.count) differences:\n" + differences.prefix(20).joined(separator: "\n"))
		}
	}

	// MARK: - Integrity

	/// Each file that the Garmin backend saves is a valid FIT file, with the strict checks of the Garmin decoder.
	///
	/// The readers in the other tests ignore a bad CRC. This test does not.
	func testSavedFilesPassTheIntegrityCheck() throws {
		for fixture in AGFitFixture.allCases {
			let reader = try fixture.read(backend: .garmin)
			try Self.assertIntegrity(of: try save(reader), messageCount: reader.messages.count + reader.garminFieldDescriptions.count,
									 label: fixture.rawValue)
		}
	}

	/// The integrity check finds a changed byte. Else the test above proves nothing.
	func testIntegrityCheckFindsADamagedFile() throws {
		let url = try save(try AGFitFixture.stradale.read(backend: .garmin))
		var data = try Data(contentsOf: url)
		data[data.count / 2] ^= 0xFF
		XCTAssertFalse(try Decoder(stream: FITSwiftSDK.InputStream(data: data)).checkIntegrity())
		XCTAssertThrowsError(try Decoder(stream: FITSwiftSDK.InputStream(data: data)).read(decodeMode: .normal))
	}

	/// Checks the header, the size and both CRCs, then decodes with the CRC check on.
	///
	/// - Parameter messageCount: The number of data messages that the file must have, with the field descriptions.
	static func assertIntegrity(of url: URL, messageCount: Int, label: String, line: UInt = #line) throws {
		let data = try Data(contentsOf: url)

		XCTAssertTrue(try Decoder(stream: FITSwiftSDK.InputStream(data: data)).checkIntegrity(), "\(label): integrity", line: line)

		// The header gives the exact size of the file: header, data, and the 2-byte file CRC.
		let headerSize = Int(data[0])
		let dataSize = data[4..<8].enumerated().reduce(0) { $0 | Int($1.element) << (8 * $1.offset) }
		XCTAssertEqual(data.count, headerSize + dataSize + 2, "\(label): file size", line: line)

		final class Counter: MesgListener {
			var count = 0
			func onMesg(_ mesg: Mesg) throws { count += 1 }
		}
		let counter = Counter()
		let decoder = Decoder(stream: FITSwiftSDK.InputStream(data: data))
		decoder.addMesgListener(counter)
		XCTAssertNoThrow(try decoder.read(decodeMode: .normal), "\(label): strict decode", line: line)
		XCTAssertEqual(counter.count, messageCount, "\(label): message count", line: line)
	}

	// MARK: - Conversion

	/// Convert all Paused Records of the largest pause run, save, and read again with both backends.
	func testConvertedFileSavesAndReadsBack() throws {
		let reader = try AGFitFixture.elemntRoam.read(backend: .garmin)
		let model = AGRawFitViewModel()
		reader.messages.forEach(model.handleFitMessage)
		model.keepFieldDescriptions(of: reader)

		let paused = reader.messages.indices.filter { reader.messages[$0].kind == .pausedRecord }
		// The pause runs of the fork messages: both backends give the messages in the same order.
		let forkMessages = try AGFitFixture.elemntRoam.read().fitMessages
		let runs = AGFitPausedRecordConverterTests.pauseRuns(in: forkMessages)
		let run = try XCTUnwrap(runs.map { $0.start...$0.end }.max { lhs, rhs in
			lhs.filter { paused.contains($0) }.count < rhs.filter { paused.contains($0) }.count
		})
		let conversion = try model.convertPausedRecords(rows: IndexSet(integersIn: run), profile: nil, ftp: nil).get()
		XCTAssertEqual(conversion.convertedCount, 1_522)
		XCTAssertTrue(model.allFitMessages.allSatisfy { $0.backend == .garmin })

		let url = temporaryURL()
		XCTAssertNil(model.write(to: url))
		try Self.assertIntegrity(of: url, messageCount: model.allFitMessages.count + reader.garminFieldDescriptions.count,
								 label: "converted ELEMNT ROAM")

		for backend in AGFitBackend.allCases {
			let saved = try read(url, backend: backend)
			let pausedCount = saved.messages.filter { $0.kind == .pausedRecord }.count
			XCTAssertEqual(pausedCount, paused.count - 1_522, "\(backend)")
			let sessions = saved.messages.compactMap(AGFitSession.init)
			XCTAssertEqual(sessions.count, 1, "\(backend)")
			XCTAssertEqual(sessions.first?.totalTimerTime?.value ?? 0,
						   AGFitSession(try XCTUnwrap(model.allFitMessages.first { $0.kind == .session }))?.totalTimerTime?.value ?? -1,
						   accuracy: 0.001, "\(backend)")
		}
	}

	// MARK: - Helpers

	private func temporaryURL() -> URL {
		let url = FileManager.default.temporaryDirectory.appending(path: "garmin-write-\(UUID().uuidString).fit")
		tempURLs.append(url)
		return url
	}

	private func save(_ reader: AGFitReader) throws -> URL {
		let url = temporaryURL()
		let error = AGFitWriter(fileURL: url).write(messages: reader.messages, fieldDescriptions: reader.descriptions)
		XCTAssertNil(error)
		return url
	}

	private func read(_ url: URL, backend: AGFitBackend) throws -> AGFitReader {
		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true, backend: backend)
		reader.read()
		return reader
	}

	/// True when the only difference is in the position or grade of a big-endian message.
	///
	/// The fork decodes some big-endian values wrong. A `grade` of FF 7F (−1.29 %) reads as 0x7FFF, the invalid value,
	/// so the fork shows no grade. Invalid `position_lat`, `position_long` and `grade` values show as 180º, 180º and 327.7 %.
	/// The Garmin encoder writes little-endian messages, so the fork reads these values of the saved file correctly.
	/// These are fork defects. The test accepts them only for a big-endian message, and only for these three fields.
	static func isForkBigEndianDefect(old: AGFitMessage, newSummary: String) -> Bool {
		guard old.isBigEndian else { return false }
		func withoutAffectedFields(_ summary: String) -> String {
			summary.split(separator: " ")
				.filter { $0.hasPrefix("lat:") == false && $0.hasPrefix("lon:") == false && $0.hasPrefix("Grde:") == false }
				.joined(separator: " ")
		}
		return withoutAffectedFields(old.summary) == withoutAffectedFields(newSummary)
	}

	/// The messages in the order that the writer writes them: the File ID message, the developer data ID messages, then the others.
	static func inWriterOrder(_ messages: [AGFitMessage]) -> [AGFitMessage] {
		let fileIds = messages.filter { $0.kind == .fileId }
		let developerDataIds = messages.filter { $0.kind == .developerDataId }
		let others = messages.filter { $0.kind != .fileId && $0.kind != .developerDataId }
		return Array(fileIds.prefix(1)) + developerDataIds + others
	}

	/// The differences of the stored fields and the developer values of two Garmin messages.
	static func differences(_ old: AGFitMessage, _ new: AGFitMessage, label: String) -> [String] {
		guard let oldMessage = old.garminMessage, let newMessage = new.garminMessage else {
			return ["\(label): not a Garmin message"]
		}
		var result: [String] = []
		if oldMessage.fieldNumbers != newMessage.fieldNumbers {
			result.append("\(label) fields: \(oldMessage.fieldNumbers) → \(newMessage.fieldNumbers)")
		}
		for field in oldMessage.fieldNumbers where rawValues(oldMessage, field) != rawValues(newMessage, field) {
			result.append("\(label) field \(field): \(rawValues(oldMessage, field)) → \(rawValues(newMessage, field))")
		}
		if old.devDataFields != new.devDataFields {
			result.append("\(label) developer fields: \(old.devDataFields) → \(new.devDataFields)")
		}
		return result
	}

	/// The stored values of a field as text. An invalid value is "invalid", so all NaN floats are the same.
	static func rawValues(_ message: AGFitGarminMessage, _ fieldNumber: UInt8) -> [String] {
		guard let field = message.profileMesg.getField(fieldNum: fieldNumber) else { return [] }
		return (0..<field.count).map { index in
			guard let raw = field.getRawValue(index: index), field.getBaseType().isInvalidValue(raw) == false else {
				return "invalid"
			}
			return "\(raw)"
		}
	}
}
