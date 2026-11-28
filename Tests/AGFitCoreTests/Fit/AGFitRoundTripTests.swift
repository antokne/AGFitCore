//
//  AGFitRoundTripTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 28/11/26.
//

import XCTest
import FitDataProtocol
@testable import AGFitCore

/// Tests that a FIT file keeps all its messages and values after a load and a save.
final class AGFitRoundTripTests: XCTestCase {

	static let elemntFileName = "2026-11-27-033717-ELEMNT-ROAM-2373-556-0"

	private var tempURLs: [URL] = []

	override func tearDownWithError() throws {
		for url in tempURLs {
			try? FileManager.default.removeItem(at: url)
		}
		tempURLs = []
	}

	/// Load, save and load again, with no changes. All messages must be the same.
	func testLoadSaveKeepsAllMessages() throws {
		let original = try read(try XCTUnwrap(URL.fitURL(name: Self.elemntFileName, ext: "fit")))

		let savedURL = try write(original.messages, fieldDescriptions: original.fieldDescriptions)
		let saved = try read(savedURL)

		XCTAssertEqual(saved.fieldDescriptions.count, original.fieldDescriptions.count)
		let differences = FitMessageComparison.differences(original: original.messages, other: saved.messages)
		XCTAssertTrue(differences.isEmpty, "\(differences.count) differences:\n" + differences.prefix(20).map(\.description).joined(separator: "\n"))
	}

	/// The ELEMNT file has messages without a decoder. The reader must keep them.
	func testReaderKeepsUnknownWahooMessages() throws {
		let original = try read(try XCTUnwrap(URL.fitURL(name: Self.elemntFileName, ext: "fit")))
		let unknownNumbers = Set(original.messages.compactMap { ($0 as? UnknownMessage)?.messageNumber })
		XCTAssertTrue(unknownNumbers.isSuperset(of: [65_281, 65_284, 65_285]), "\(unknownNumbers.sorted())")
	}

	// MARK: - Helpers

	struct ReadResult {
		let messages: [FitMessage]
		let fieldDescriptions: [FieldDescriptionMessage]
	}

	func read(_ url: URL) throws -> ReadResult {
		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true)
		reader.read(messageTypes: AGFitReader.defaultMessages)
		XCTAssertFalse(reader.messages.isEmpty, "No messages in \(url.lastPathComponent)")
		return ReadResult(messages: reader.messages, fieldDescriptions: reader.fieldDescriptions)
	}

	func write(_ messages: [FitMessage], fieldDescriptions: [FieldDescriptionMessage]) throws -> URL {
		let url = try XCTUnwrap(URL.tempFitFile())
		tempURLs.append(url)
		let writer = AGFitWriter(fileURL: url)
		if let error = writer.write(messages: messages, fieldDescriptions: fieldDescriptions) {
			XCTFail("Write failed: \(error)")
		}
		return url
	}
}
