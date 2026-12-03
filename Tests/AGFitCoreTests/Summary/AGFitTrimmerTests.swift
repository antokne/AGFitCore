//
//  AGFitTrimmerTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 2/12/26.
//

import XCTest
import FITSwiftSDK
@testable import AGFitCore

/// Tests the trim of the start and the end of an activity with the ELEMNT ROAM file.
final class AGFitTrimmerTests: XCTestCase {

	private let trimmer = AGFitTrimmer()
	private var messages: [AGFitMessage] = []
	private var fieldDescriptions: [AGFitFieldDescription] = []

	/// The indices of the Records (20), in file order.
	private var records: [Int] = []

	override func setUpWithError() throws {
		let url = try XCTUnwrap(URL.fitURL(name: AGFitRoundTripTests.elemntFileName, ext: "fit"))
		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true)
		reader.read()
		messages = reader.messages
		fieldDescriptions = reader.fieldDescriptions
		records = messages.indices.filter { messages[$0].kind == .record }
		XCTAssertGreaterThan(records.count, 100)
	}

	/// The Record at a part of the Record list, for example 0.25 for the Record at one quarter.
	private func record(at fraction: Double) -> Int {
		records[Int(Double(records.count - 1) * fraction)]
	}

	private func date(_ index: Int) throws -> Date {
		try XCTUnwrap(AGFitRecord(messages[index])?.timestamp)
	}

	private func distance(_ index: Int) throws -> Double {
		try XCTUnwrap(AGFitRecord(messages[index])?.distance?.converted(to: .meters).value)
	}

	/// The distance of the first Record. It has no distance in this file, so it is at 0 m.
	private func firstDistance() -> Double {
		AGFitRecord(messages[records[0]])?.distance?.converted(to: .meters).value ?? 0
	}

	private func trimAndRebuild(keepStart: Int?, keepEnd: Int?) throws -> (trim: AGFitTrim, messages: [AGFitMessage]) {
		let baseline = AGFitSummaryBaseline(messages: messages, edit: .trim)
		let trim = try trimmer.trim(messages: messages, keepStart: keepStart, keepEnd: keepEnd).get()
		let rebuild = AGFitSummaryRebuilder(maximumRule: .recalculate).rebuild(messages: trim.messages, baseline: baseline)
		return (trim, rebuild.messages)
	}

	// MARK: - Validation

	func testValidateRejectsPausedRecord() throws {
		let paused = try XCTUnwrap(messages.firstIndex { $0.kind == .pausedRecord })
		XCTAssertEqual(validationError(keepStart: paused, keepEnd: nil), .notARecord(index: paused))
	}

	func testValidateRejectsOtherMessage() throws {
		let lap = try XCTUnwrap(messages.firstIndex { $0.kind == .lap })
		XCTAssertEqual(validationError(keepStart: nil, keepEnd: lap), .notARecord(index: lap))
	}

	func testValidateRejectsEmptyRange() {
		XCTAssertEqual(validationError(keepStart: record(at: 0.6), keepEnd: record(at: 0.4)), .emptyRange)
		XCTAssertEqual(validationError(keepStart: record(at: 0.5), keepEnd: record(at: 0.5)), .emptyRange)
	}

	func testValidateRejectsNoChange() {
		XCTAssertEqual(validationError(keepStart: nil, keepEnd: nil), .nothingToTrim)
		XCTAssertEqual(validationError(keepStart: records.first, keepEnd: records.last), .nothingToTrim)
	}

	func testValidateRejectsOneRecord() {
		XCTAssertEqual(validationError(keepStart: records[records.count - 1], keepEnd: nil), .emptyRange)
		XCTAssertNil(validationError(keepStart: records[records.count - 2], keepEnd: nil))
	}

	// MARK: - Trim before

	func testTrimBeforeRebasesDistanceAndStartTime() throws {
		let keepStart = record(at: 0.25)
		let startDate = try date(keepStart)
		let startDistance = try distance(keepStart)
		let lastDistance = try distance(try XCTUnwrap(records.last))
		let firstDistance = firstDistance()

		let (trim, trimmed) = try trimAndRebuild(keepStart: keepStart, keepEnd: nil)

		XCTAssertEqual(trim.summary.removedRecordCount, records.firstIndex(of: keepStart))
		XCTAssertEqual(trim.summary.removedDistance, startDistance - firstDistance, accuracy: 0.01)
		XCTAssertEqual(trim.summary.removedDuration, startDate.timeIntervalSince(try date(records[0])), accuracy: 0.5)

		let keptRecords = trimmed.compactMap { $0.kind == .record ? AGFitRecord($0) : nil }
		XCTAssertEqual(keptRecords.count, records.count - trim.summary.removedRecordCount)
		XCTAssertEqual(try XCTUnwrap(keptRecords.first?.distance?.value), 0, accuracy: 0.01)
		XCTAssertEqual(try XCTUnwrap(keptRecords.last?.distance?.value), lastDistance - startDistance, accuracy: 0.01)
		XCTAssertTrue(keptRecords.allSatisfy { ($0.timestamp ?? .distantPast) >= startDate })

		// The first timer Event is a start Event at the first kept Record.
		let firstTimer = try XCTUnwrap(trimmed.lazy.compactMap(AGFitEvent.init).first { $0.isTimer })
		XCTAssertEqual(firstTimer.timerEventType, .start)
		XCTAssertEqual(firstTimer.timestamp, startDate)

		let session = try XCTUnwrap(trimmed.lazy.compactMap(AGFitSession.init).first)
		XCTAssertEqual(session.startTime, startDate)
		XCTAssertEqual(try XCTUnwrap(session.totalDistance?.value), lastDistance - startDistance, accuracy: 1)
		let lap = try XCTUnwrap(trimmed.lazy.compactMap(AGFitLap.init).first)
		XCTAssertEqual(lap.startTime, startDate)
	}

	func testTrimBeforeKeepsSetupMessagesAndDeletesOldMessages() throws {
		let keepStart = record(at: 0.25)
		let startDate = try date(keepStart)

		let (_, trimmed) = try trimAndRebuild(keepStart: keepStart, keepEnd: nil)

		for number in AGFitTrimmer.setupMessageNumbers {
			XCTAssertEqual(trimmed.filter { $0.globalNumber == number }.count,
						   messages.filter { $0.globalNumber == number }.count,
						   "Message \(number)")
		}
		XCTAssertEqual(trimmed.filter { $0.kind == .deviceInfo }.count, messages.filter { $0.kind == .deviceInfo }.count)
		// The zones have no timestamp and come after the first Record in this file.
		for kind in [AGFitMessageKind.heartRateZone, .powerZone, .workout] {
			XCTAssertEqual(trimmed.filter { $0.kind == kind }.count, messages.filter { $0.kind == kind }.count, "\(kind)")
		}
		XCTAssertGreaterThan(messages.filter { $0.kind == .powerZone }.count, 0)

		let summaryKinds: Set<AGFitMessageKind> = [.lap, .session, .activity, .deviceInfo]
		let old = trimmed.filter { message in
			guard summaryKinds.contains(message.kind) == false,
				  AGFitTrimmer.setupMessageNumbers.contains(message.globalNumber) == false,
				  let timestamp = message.garminMessage.date(AGFitTrimmer.timestampFieldNumber) else {
				return false
			}
			return timestamp < startDate
		}
		XCTAssertTrue(old.isEmpty, "\(old.count) messages before the start: \(old.prefix(5).map(\.name))")
	}

	func testPreviewMatchesTrimAndChangesNothing() throws {
		let keepStart = record(at: 0.3)
		let keepEnd = record(at: 0.7)
		let distanceBefore = try distance(keepStart)
		let count = messages.count

		let preview = try trimmer.preview(messages: messages, keepStart: keepStart, keepEnd: keepEnd).get()

		XCTAssertEqual(messages.count, count)
		XCTAssertEqual(try distance(keepStart), distanceBefore, "A preview does not rebase the distance")
		let trim = try trimmer.trim(messages: messages, keepStart: keepStart, keepEnd: keepEnd).get()
		XCTAssertEqual(preview, trim.summary)
	}

	// MARK: - Trim after

	func testTrimAfterSetsEndTimesAndAddsStopEvent() throws {
		let keepEnd = record(at: 0.75)
		let endDate = try date(keepEnd)
		let endDistance = try distance(keepEnd)
		let firstDistance = firstDistance()
		XCTAssertFalse(AGFitTrimmer.timerIsStopped(in: messages, before: keepEnd + 1))

		let (trim, trimmed) = try trimAndRebuild(keepStart: nil, keepEnd: keepEnd)

		let keepEndPosition = try XCTUnwrap(records.firstIndex(of: keepEnd))
		XCTAssertEqual(trim.summary.removedRecordCount, records.count - 1 - keepEndPosition)
		XCTAssertEqual(trim.summary.addedTimerEventCount, 1)

		let keptRecords = trimmed.compactMap { $0.kind == .record ? AGFitRecord($0) : nil }
		XCTAssertEqual(keptRecords.last?.timestamp, endDate)
		// The distance does not change after a trim of the end.
		XCTAssertEqual(keptRecords.first?.distance?.value ?? 0, firstDistance, accuracy: 0.01)

		// The last timer Event is a stop Event at the last kept Record, just after it.
		let lastRecord = try XCTUnwrap(trimmed.lastIndex { $0.kind == .record })
		let stop = try XCTUnwrap(AGFitEvent(trimmed[lastRecord + 1]))
		XCTAssertTrue(stop.isTimer)
		XCTAssertTrue(try XCTUnwrap(stop.timerEventType.map(AGFitPausedRecordConverter.isStop)))
		XCTAssertEqual(stop.timestamp, endDate)
		let lastTimer = try XCTUnwrap(trimmed.lazy.compactMap(AGFitEvent.init).last { $0.isTimer })
		XCTAssertTrue(lastTimer.message === stop.message)

		let session = try XCTUnwrap(trimmed.lazy.compactMap(AGFitSession.init).last)
		XCTAssertEqual(session.timestamp, endDate)
		XCTAssertEqual(try XCTUnwrap(session.totalDistance?.value), endDistance - firstDistance, accuracy: 1)
		let lap = try XCTUnwrap(trimmed.lazy.compactMap(AGFitLap.init).last)
		XCTAssertEqual(lap.timestamp, endDate)
		let activity = try XCTUnwrap(trimmed.lazy.compactMap(AGFitActivity.init).first)
		XCTAssertEqual(activity.timestamp, endDate)

		XCTAssertTrue(trimmed.allSatisfy { message in
			guard message.kind != .activity,
				  let timestamp = message.garminMessage.date(AGFitTrimmer.timestampFieldNumber) else {
				return true
			}
			return timestamp <= endDate
		})
	}

	// MARK: - Both ends

	func testTrimBothEndsRecalculatesTimes() throws {
		let keepStart = record(at: 0.2)
		let keepEnd = record(at: 0.8)
		let startDate = try date(keepStart)
		let endDate = try date(keepEnd)

		let (_, trimmed) = try trimAndRebuild(keepStart: keepStart, keepEnd: keepEnd)

		let session = try XCTUnwrap(trimmed.lazy.compactMap(AGFitSession.init).first)
		XCTAssertEqual(session.startTime, startDate)
		XCTAssertEqual(session.timestamp, endDate)
		XCTAssertEqual(try XCTUnwrap(session.totalElapsedTime?.value), endDate.timeIntervalSince(startDate), accuracy: 1)
		XCTAssertLessThanOrEqual(try XCTUnwrap(session.totalTimerTime?.value), endDate.timeIntervalSince(startDate) + 1)
		XCTAssertEqual(try XCTUnwrap(session.totalDistance?.value), try distance(keepEnd) - distance(keepStart), accuracy: 1)
		XCTAssertFalse(trimmed.contains { $0.kind == .pausedRecord && (AGFitRecord($0)?.timestamp ?? startDate) < startDate })
	}

	// MARK: - Maximums

	/// No record has more than 444 W, but ELEMNT recorded 456 W in the summary. A trim recalculates the maximum.
	func testTrimRecalculatesMaximums() throws {
		let keepEnd = record(at: 0.9)
		let keptPower = messages[...keepEnd].compactMap { $0.kind == .record ? AGFitRecord($0)?.power?.value : nil }.max()

		let baseline = AGFitSummaryBaseline(messages: messages, edit: .trim)
		let trim = try trimmer.trim(messages: messages, keepStart: nil, keepEnd: keepEnd).get()
		let rebuild = AGFitSummaryRebuilder(maximumRule: .recalculate).rebuild(messages: trim.messages, baseline: baseline)

		let session = try XCTUnwrap(rebuild.messages.lazy.compactMap(AGFitSession.init).first)
		XCTAssertEqual(session.maximumPower?.value, keptPower)
		XCTAssertLessThan(try XCTUnwrap(session.maximumPower?.value), 456)
		XCTAssertTrue(rebuild.reports.allSatisfy { $0.keptOriginalMaximumFields.isEmpty })
	}

	// MARK: - Trim point in a pause

	func testTrimBeforeInPauseEndsThePause() throws {
		// Stop the timer just before a Record and start it again some Records later.
		let keepStart = record(at: 0.5)
		let resumeRecord = records[try XCTUnwrap(records.firstIndex(of: keepStart)) + 5]
		let stop = AGFitMessage.timerEvent(timestamp: try date(keepStart).addingTimeInterval(-1), type: .stop)
		let resume = AGFitMessage.timerEvent(timestamp: try date(resumeRecord), type: .start)
		messages.insert(resume, at: resumeRecord)
		messages.insert(stop, at: keepStart)
		let newKeepStart = keepStart + 1
		XCTAssertTrue(AGFitTrimmer.timerIsStopped(in: messages, before: newKeepStart))

		let trim = try trimmer.trim(messages: messages, keepStart: newKeepStart, keepEnd: nil).get()

		XCTAssertFalse(trim.messages.contains { $0 === resume }, "The start Event that ended the pause is deleted")
		XCTAssertFalse(trim.messages.contains { $0 === stop })
		let firstTimer = try XCTUnwrap(trim.messages.lazy.compactMap(AGFitEvent.init).first { $0.isTimer })
		XCTAssertEqual(firstTimer.timerEventType, .start)
		XCTAssertEqual(firstTimer.timestamp, try date(newKeepStart))
	}

	// MARK: - Sessions

	func testTrimDeletesSessionInCutPart() throws {
		// Make a file with 2 Sessions: a new Session ends at one third of the Records.
		let split = record(at: 0.33)
		let firstSession = AGFitMessage.session(timestamp: try date(split),
												startTime: try date(records[0]),
												totalElapsedTime: 0,
												totalTimerTime: 0)
		messages.insert(firstSession, at: split + 1)
		records = messages.indices.filter { messages[$0].kind == .record }
		XCTAssertEqual(messages.filter { $0.kind == .session }.count, 2)

		let keepStart = record(at: 0.5)
		let startDate = try date(keepStart)
		let (trim, trimmed) = try trimAndRebuild(keepStart: keepStart, keepEnd: nil)

		XCTAssertEqual(trim.summary.removedSessionCount, 1)
		XCTAssertFalse(trimmed.contains { $0 === firstSession })
		let sessions = trimmed.compactMap(AGFitSession.init)
		XCTAssertEqual(sessions.count, 1)
		XCTAssertEqual(sessions.first?.startTime, startDate)
	}

	func testTrimShortensSessionAtTrimPoint() throws {
		let split = record(at: 0.33)
		let firstSession = AGFitMessage.session(timestamp: try date(split),
												startTime: try date(records[0]),
												totalElapsedTime: 0,
												totalTimerTime: 0)
		messages.insert(firstSession, at: split + 1)
		records = messages.indices.filter { messages[$0].kind == .record }

		let keepStart = record(at: 0.1)
		let (trim, trimmed) = try trimAndRebuild(keepStart: keepStart, keepEnd: nil)

		XCTAssertEqual(trim.summary.removedSessionCount, 0)
		let sessions = trimmed.compactMap(AGFitSession.init)
		XCTAssertEqual(sessions.count, 2)
		XCTAssertEqual(sessions.first?.startTime, try date(keepStart))
		XCTAssertEqual(sessions.first?.timestamp, try date(split))
	}

	// MARK: - Round trip

	func testTrimSaveAndLoadKeepsAllMessages() throws {
		let (_, trimmed) = try trimAndRebuild(keepStart: record(at: 0.2), keepEnd: record(at: 0.8))

		let url = try XCTUnwrap(URL.tempFitFile())
		defer { try? FileManager.default.removeItem(at: url) }
		XCTAssertNil(AGFitWriter(fileURL: url).write(messages: trimmed, fieldDescriptions: fieldDescriptions))
		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true)
		reader.read()

		XCTAssertEqual(reader.fieldDescriptions.count, fieldDescriptions.count)
		let differences = FitMessageComparison.differences(original: trimmed, other: reader.messages)
		let text = differences.prefix(20).map(\.description).joined(separator: "\n")
		XCTAssertTrue(differences.isEmpty, "\(differences.count) differences:\n" + text)
	}

	// MARK: - Chart helpers

	func testRecordIndexForElapsedAndDistance() throws {
		let target = record(at: 0.5)
		let elapsed = try date(target).timeIntervalSince(try date(records[0]))
		XCTAssertEqual(trimmer.firstRecordIndex(in: messages, atOrAfterElapsed: elapsed), target)
		XCTAssertEqual(trimmer.lastRecordIndex(in: messages, atOrBeforeElapsed: elapsed), target)

		let meters = try distance(target)
		let first = try XCTUnwrap(trimmer.firstRecordIndex(in: messages, atOrAfterDistance: meters))
		XCTAssertEqual(try distance(first), meters, accuracy: 0.01)
		let last = try XCTUnwrap(trimmer.lastRecordIndex(in: messages, atOrBeforeDistance: meters))
		XCTAssertEqual(try distance(last), meters, accuracy: 0.01)
	}

	// MARK: - Helpers

	private func validationError(keepStart: Int?, keepEnd: Int?) -> AGFitTrimSelectionError? {
		if case .failure(let error) = trimmer.validate(messages: messages, keepStart: keepStart, keepEnd: keepEnd) {
			return error
		}
		return nil
	}
}
