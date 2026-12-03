//
//  AGFitSummaryRebuilderTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 3/12/26.
//

import XCTest
@testable import AGFitCore

/// Tests the Phase 1 rules of `docs/summary-rebuild-fields-plan.md` (fit-viewer-mac).
final class AGFitSummaryRebuilderTests: XCTestCase {

	static let garminFileName = "2022-01-05-12-09-29"
	static let routeFileName = "edition-zero-mains-2022-route"

	private func read(_ name: String) throws -> [AGFitMessage] {
		let url = try XCTUnwrap(URL.fitURL(name: name, ext: "fit"))
		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true)
		reader.read()
		XCTAssertFalse(reader.messages.isEmpty)
		return reader.messages
	}

	private func rebuildWithNoChange(_ messages: [AGFitMessage]) -> AGFitSummaryRebuildResult {
		AGFitSummaryRebuilder().rebuild(messages: messages, baseline: AGFitSummaryBaseline(messages: messages, edit: .none))
	}

	// MARK: - No change

	/// Garmin writes the Lap timestamp 25.566 s after the elapsed time ends, and "lap" in the Session event.
	/// With no change, the rebuild gives the original times, event and local timestamp.
	func testGarminNoChangeKeepsTimesEventAndLocalTime() throws {
		let original = try read(Self.garminFileName)
		let rebuild = rebuildWithNoChange(try read(Self.garminFileName))

		// Lap and Session: event 0, elapsed 7, timer 8, ascent and descent.
		let fields: [UInt16: [UInt8]] = [19: [0, 7, 8, 21, 22], 18: [0, 7, 8, 22, 23], 34: [5]]
		XCTAssertEqual(rebuild.reports.map(\.messageNumber), [19, 18, 34])
		for report in rebuild.reports {
			for field in fields[report.messageNumber] ?? [] {
				XCTAssertEqual(rebuild.messages[report.index].rawNumericValue(for: field),
							   original[report.index].rawNumericValue(for: field),
							   "message \(report.messageNumber) field \(field)")
			}
		}
	}

	/// Garmin does not count zero cadence and truncates: 67.59 rpm gives 67.
	func testGarminAverageCadenceDoesNotCountZero() throws {
		let original = try read(Self.garminFileName)
		let rebuild = rebuildWithNoChange(try read(Self.garminFileName))
		let lap = try XCTUnwrap(rebuild.reports.first { $0.messageNumber == 19 })
		XCTAssertEqual(rebuild.messages[lap.index].rawNumericValue(for: 17), original[lap.index].rawNumericValue(for: 17))
	}

	/// The ELEMNT radar file has a timer time with a fraction of a second (1361.275 s). The rebuild keeps it.
	func testNoChangeKeepsFractionOfTimerTime() throws {
		let original = try read("radar-disconnected")
		let rebuild = rebuildWithNoChange(try read("radar-disconnected"))
		for report in rebuild.reports where report.messageNumber != 34 {
			XCTAssertEqual(rebuild.messages[report.index].rawNumericValue(for: 8),
						   original[report.index].rawNumericValue(for: 8))
		}
	}

	/// The rebuild does not change a course file.
	func testCourseFileIsNotRebuilt() throws {
		let messages = try read(Self.routeFileName)
		let rebuild = rebuildWithNoChange(messages)
		XCTAssertTrue(rebuild.reports.isEmpty)
		XCTAssertTrue(zip(rebuild.messages, messages).allSatisfy { $0 === $1 })
	}

	// MARK: - Trim

	/// ELEMNT Records have the `ascent` and `descent` developer fields, and the last values are the Session totals.
	/// A trim uses them: value at the last kept Record − value at the first kept Record.
	func testTrimUsesWahooDeveloperFields() throws {
		let messages = try read(AGFitRoundTripTests.elemntFileName)
		let records = messages.indices.filter { messages[$0].kind == .record }
		let keepEnd = records[records.count / 2]

		let baseline = AGFitSummaryBaseline(messages: messages, edit: .trim)
		XCTAssertTrue(baseline.usesWahooAscentField)
		XCTAssertTrue(baseline.usesWahooDescentField)

		let keptRecords = messages[...keepEnd].compactMap { $0.kind == .record ? AGFitRecord($0) : nil }
		let expectedAscent = try XCTUnwrap(AGFitAscentRule.developerFieldChange(records: keptRecords, name: "ascent"))

		let trim = try AGFitTrimmer().trim(messages: messages, keepStart: nil, keepEnd: keepEnd).get()
		let rebuild = AGFitSummaryRebuilder(maximumRule: .recalculate).rebuild(messages: trim.messages, baseline: baseline)
		let sessionReport = try XCTUnwrap(rebuild.reports.first { $0.messageNumber == 18 })
		let ascent = try XCTUnwrap(sessionReport.adjustedFields.first { $0.fieldNumber == 22 })
		XCTAssertEqual(ascent.method, .wahooDeveloperField)
		XCTAssertEqual(ascent.originalValue, 160)
		XCTAssertEqual(ascent.newValue, expectedAscent, accuracy: 0.001)
		XCTAssertLessThan(ascent.newValue, 160)
		XCTAssertEqual(rebuild.messages[sessionReport.index].rawNumericValue(for: 22), expectedAscent.rounded())
	}

	/// The Garmin file has no developer fields. A trim of the end uses original + (calculated after − calculated before).
	func testGarminTrimAdjustsAscentByCalculatedChange() throws {
		let messages = try read(Self.garminFileName)
		let records = messages.indices.filter { messages[$0].kind == .record }
		let baseline = AGFitSummaryBaseline(messages: messages, edit: .trim)
		XCTAssertFalse(baseline.usesWahooAscentField)

		let trim = try AGFitTrimmer().trim(messages: messages, keepStart: nil, keepEnd: records[records.count / 2]).get()
		let rebuild = AGFitSummaryRebuilder(maximumRule: .recalculate).rebuild(messages: trim.messages, baseline: baseline)
		let sessionReport = try XCTUnwrap(rebuild.reports.first { $0.messageNumber == 18 })
		let ascent = try XCTUnwrap(sessionReport.adjustedFields.first { $0.fieldNumber == 22 })
		guard case .calculatedChange(let before, let after) = ascent.method else {
			return XCTFail("method \(ascent.method)")
		}
		XCTAssertEqual(ascent.originalValue, 663)
		XCTAssertEqual(ascent.newValue, 663 + after - before, accuracy: 0.001)
		XCTAssertLessThan(after, before)
	}

	// MARK: - Ascent rule

	private func record(_ seconds: Double, altitude: Double?) -> AGFitRecord {
		AGFitRecord(timestamp: Date(timeIntervalSince1970: 1_000_000_000 + seconds), altitude: altitude)
	}

	func testAscentRuleCases() {
		let before = [record(0, altitude: 10), record(1, altitude: 20), record(2, altitude: 30)]
		let after = Array(before.prefix(2))
		func outcome(original: Double?, before: [AGFitRecord], after: [AGFitRecord]) -> AGFitAscentRule.Outcome {
			AGFitAscentRule.outcome(direction: .ascent, original: original,
									records: AGFitAscentRule.Records(before: before, after: after),
									usesWahooTrimRule: false, threshold: 1.5)
		}

		XCTAssertEqual(outcome(original: nil, before: before, after: after), .absent)
		XCTAssertEqual(outcome(original: 25, before: before, after: before), .value(25, original: 25, method: .unchanged))
		XCTAssertEqual(outcome(original: 25, before: before, after: after),
					   .value(15, original: 25, method: .calculatedChange(before: 20, after: 10)))
		// Less than 0 gives 0.
		XCTAssertEqual(outcome(original: 5, before: before, after: after),
					   .value(0, original: 5, method: .calculatedChange(before: 20, after: 10)))

		let noAltitude = [record(0, altitude: nil), record(1, altitude: nil), record(2, altitude: nil)]
		XCTAssertEqual(outcome(original: 25, before: noAltitude, after: Array(noAltitude.prefix(2))), .removed)
		XCTAssertEqual(outcome(original: 25, before: noAltitude, after: noAltitude),
					   .value(25, original: 25, method: .unchanged))
	}

	// MARK: - Calories

	func testAccumulatedCalories() {
		XCTAssertNil(AGFitSummaryRebuilder.accumulatedCalories(records: [record(0, altitude: nil)], base: nil))
	}
}
