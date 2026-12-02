//
//  AGFitRoundTripTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 28/11/26.
//

import XCTest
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

	/// Load, save and load again for each fixture file (migration plan, Phase 1, step 5).
	///
	/// The messages must be the same, and the timeline text of each message must be the same.
	func testLoadSaveKeepsAllMessagesInAllFixtures() throws {
		let saved = AGFitGoldenEnvironment.pin()
		defer { saved.restore() }

		for fixture in AGFitFixture.allCases {
			let original = try read(try fixture.url)
			let savedURL = try write(original.messages, fieldDescriptions: original.fieldDescriptions)
			let reread = try read(savedURL)

			XCTAssertEqual(reread.fieldDescriptions.count, original.fieldDescriptions.count, fixture.rawValue)
			let differences = FitMessageComparison.differences(original: original.messages, other: reread.messages)
			XCTAssertTrue(differences.isEmpty, "\(fixture.rawValue): \(differences.count) differences:\n"
						  + differences.prefix(20).map(\.description).joined(separator: "\n"))

			// The writer moves messages 206 and 207 to the start of the file. Compare those without their position.
			let unordered = FitMessageComparison.unorderedMessageNumbers
			func text(_ messages: [AGFitMessage], ordered: Bool) -> [AGFitGoldenMessage] {
				let list = messages.filter { unordered.contains($0.globalNumber) != ordered }
				let text = AGFitGoldenMessage.list(list)
				return ordered ? text : text.sorted { $0.summary < $1.summary }
			}
			let textDifferences = AGFitGoldenJSON.differences("messages", expected: text(original.messages, ordered: true),
															  actual: text(reread.messages, ordered: true))
				+ AGFitGoldenJSON.differences("unordered messages",
											  expected: text(original.messages, ordered: false).map(\.summary),
											  actual: text(reread.messages, ordered: false).map(\.summary))
			XCTAssertTrue(textDifferences.isEmpty, "\(fixture.rawValue): \(textDifferences.count) text differences:\n"
						  + textDifferences.prefix(20).joined(separator: "\n"))
		}
	}

	/// The ELEMNT file has messages without a decoder. The reader must keep them.
	func testReaderKeepsUnknownWahooMessages() throws {
		let original = try read(try XCTUnwrap(URL.fitURL(name: Self.elemntFileName, ext: "fit")))
		let unknownNumbers = Set(original.messages.filter { $0.kind == .unknown }.map(\.globalNumber))
		XCTAssertTrue(unknownNumbers.isSuperset(of: [65_281, 65_284, 65_285]), "\(unknownNumbers.sorted())")
	}

	// MARK: - Rebuild through the accumulator

	/// Recalculated fields that do not match the ELEMNT values yet.
	///
	/// A known gap does not fail the test. The test fails when a known gap starts to match,
	/// so this list can only get shorter. Remove a field from this list when its calculation matches.
	///
	/// Values for the ELEMNT ROAM file (original → rebuilt):
	/// - 17/18 avg cadence: 79 → 75. The rebuild does not count zero cadence (the Garmin rule). ELEMNT does not use
	///   this rule. Cadence ≥ 40 rpm gives 79.3, but this rule is not confirmed.
	/// - 19/20 avg power: 182 → 185. ELEMNT avg power = its total work / timer time. ELEMNT counts zero power.
	///   Its total work comes from the power sensor, not from the 1 Hz records, so the records cannot give 182.
	/// - Total ascent and descent match: `AGFitAscentRule` keeps the original value when the Records do not change.
	/// - 33/34 normalized power: 209 → 206. ELEMNT treats pauses or dropouts in a different way. The method is not known.
	/// - 35 TSS: 53.6 → 52.6, and 36 IF: 0.761 → 0.750. These follow from NP.
	/// - 41/48 total work: 613,746 → 622,660 J. The sum of the 1 Hz record power is 1.4 % higher than the ELEMNT value.
	static let knownGaps: [UInt16: Set<UInt8>] = [
		19: [17, 19, 33, 41],
		18: [18, 20, 34, 35, 36, 48]
	]

	/// Load, rebuild the Lap, Session and Activity messages through AGAccumulator, save, and load again.
	///
	/// All messages that are not summary messages must be the same.
	/// Each summary field must match the original within its tolerance, be a known gap, or be copied.
	func testRebuildSummaryMatchesOriginal() throws {
		let original = try read(try XCTUnwrap(URL.fitURL(name: Self.elemntFileName, ext: "fit")))

		let rebuild = AGFitSummaryRebuilder().rebuild(messages: original.messages,
													  baseline: AGFitSummaryBaseline(messages: original.messages, edit: .none))
		let savedURL = try write(rebuild.messages, fieldDescriptions: original.fieldDescriptions)
		let saved = try read(savedURL)

		let otherDifferences = FitMessageComparison.differences(original: original.messages,
																other: saved.messages,
																skippedMessageNumbers: AGFitSummaryComparison.summaryMessageNumbers)
		XCTAssertTrue(otherDifferences.isEmpty, otherDifferences.prefix(20).map(\.description).joined(separator: "\n"))

		XCTAssertEqual(rebuild.reports.map(\.messageNumber), [19, 18, 34])

		let comparison = AGFitSummaryComparison(original: original.messages,
												saved: saved.messages,
												reports: rebuild.reports,
												knownGaps: Self.knownGaps)
		print(comparison.report)
		for report in rebuild.reports {
			print("\(AGFitSummaryComparison.FieldResult.messageName(report.messageNumber)): recalculated \(report.recalculatedFields), removed \(report.removedFields), copied \(report.copiedFields.fieldNumbers)")
		}

		XCTAssertTrue(comparison.unexpectedGaps.isEmpty,
					  "New differences:\n" + comparison.unexpectedGaps.map(\.description).joined(separator: "\n"))
		XCTAssertTrue(comparison.resolvedKnownGaps.isEmpty,
					  "Known gaps that match now. Remove them from knownGaps:\n" + comparison.resolvedKnownGaps.map(\.description).joined(separator: "\n"))
	}

	// MARK: - Helpers

	struct ReadResult {
		let messages: [AGFitMessage]
		let fieldDescriptions: [AGFitFieldDescription]
	}

	func read(_ url: URL) throws -> ReadResult {
		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true)
		reader.read()
		XCTAssertFalse(reader.messages.isEmpty, "No messages in \(url.lastPathComponent)")
		return ReadResult(messages: reader.messages, fieldDescriptions: reader.fieldDescriptions)
	}

	func write(_ messages: [AGFitMessage], fieldDescriptions: [AGFitFieldDescription]) throws -> URL {
		let url = try XCTUnwrap(URL.tempFitFile())
		tempURLs.append(url)
		let writer = AGFitWriter(fileURL: url)
		if let error = writer.write(messages: messages, fieldDescriptions: fieldDescriptions) {
			XCTFail("Write failed: \(error)")
		}
		return url
	}
}
