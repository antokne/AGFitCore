//
//  AGFitGarminWriterTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import XCTest
import FITSwiftSDK
@testable import AGFitCore

/// Tests `AGFitWriter`, the Garmin FIT SDK encoder.
final class AGFitGarminWriterTests: XCTestCase {

	private var tempURLs: [URL] = []

	override func tearDown() {
		for url in tempURLs {
			try? FileManager.default.removeItem(at: url)
		}
		tempURLs = []
	}

	// MARK: - Round trip

	/// Read, save and read again. Each message has the same fields with the same stored values.
	func testRoundTripKeepsAllMessagesAndFields() throws {
		for fixture in AGFitFixture.allCases {
			let original = try fixture.read()
			let saved = try read(try save(original))

			let expected = Self.inWriterOrder(original.messages)
			XCTAssertEqual(saved.messages.map(\.globalNumber), expected.map(\.globalNumber), fixture.rawValue)
			XCTAssertEqual(saved.fieldDescriptions.count, original.fieldDescriptions.count, fixture.rawValue)

			var differences: [String] = []
			for (index, (old, new)) in zip(expected, saved.messages).enumerated() {
				differences += Self.differences(old, new, label: "\(fixture.rawValue) #\(index) message \(old.globalNumber)")
			}
			XCTAssertTrue(differences.isEmpty, "\(differences.count) differences:\n" + differences.prefix(20).joined(separator: "\n"))
		}
	}

	// MARK: - Integrity

	/// Each file that the writer saves is a valid FIT file, with the strict checks of the Garmin decoder.
	///
	/// The readers in the other tests ignore a bad CRC. This test does not.
	func testSavedFilesPassTheIntegrityCheck() throws {
		for fixture in AGFitFixture.allCases {
			let reader = try fixture.read()
			try Self.assertIntegrity(of: try save(reader), messageCount: reader.messages.count + reader.fieldDescriptions.count,
									 label: fixture.rawValue)
		}
	}

	/// The integrity check finds a changed byte. Else the test above proves nothing.
	func testIntegrityCheckFindsADamagedFile() throws {
		let url = try save(try AGFitFixture.stradale.read())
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

	/// Convert all Paused Records of the largest pause run, save, and read again.
	func testConvertedFileSavesAndReadsBack() throws {
		let reader = try AGFitFixture.elemntRoam.read()
		let model = AGRawFitViewModel()
		reader.messages.forEach(model.handleFitMessage)
		model.keepFieldDescriptions(of: reader)

		let paused = reader.messages.indices.filter { reader.messages[$0].kind == .pausedRecord }
		let runs = AGFitPausedRecordConverterTests.pauseRuns(in: reader.messages)
		let run = try XCTUnwrap(runs.map { $0.start...$0.end }.max { lhs, rhs in
			lhs.filter { paused.contains($0) }.count < rhs.filter { paused.contains($0) }.count
		})
		let conversion = try model.convertPausedRecords(rows: IndexSet(integersIn: run), profile: nil, ftp: nil).get()
		XCTAssertEqual(conversion.convertedCount, 1_522)

		let url = temporaryURL()
		XCTAssertNil(model.write(to: url))
		try Self.assertIntegrity(of: url, messageCount: model.allFitMessages.count + reader.fieldDescriptions.count,
								 label: "converted ELEMNT ROAM")

		let saved = try read(url)
		let pausedCount = saved.messages.filter { $0.kind == .pausedRecord }.count
		XCTAssertEqual(pausedCount, paused.count - 1_522)
		let sessions = saved.messages.compactMap(AGFitSession.init)
		XCTAssertEqual(sessions.count, 1)
		XCTAssertEqual(sessions.first?.totalTimerTime?.value ?? 0,
					   AGFitSession(try XCTUnwrap(model.allFitMessages.first { $0.kind == .session }))?.totalTimerTime?.value ?? -1,
					   accuracy: 0.001)
	}


	// MARK: - Helpers

	private func temporaryURL() -> URL {
		let url = FileManager.default.temporaryDirectory.appending(path: "garmin-write-\(UUID().uuidString).fit")
		tempURLs.append(url)
		return url
	}

	private func save(_ reader: AGFitReader) throws -> URL {
		let url = temporaryURL()
		let error = AGFitWriter(fileURL: url).write(messages: reader.messages, fieldDescriptions: reader.fieldDescriptions)
		XCTAssertNil(error)
		return url
	}

	private func read(_ url: URL) throws -> AGFitReader {
		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true)
		reader.read()
		return reader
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
		let oldMessage = old.garminMessage
		let newMessage = new.garminMessage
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
