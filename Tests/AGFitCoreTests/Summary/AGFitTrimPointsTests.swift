//
//  AGFitTrimPointsTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 2/12/26.
//

import XCTest
@testable import AGFitCore

/// Tests the trim points and the edit count with the ELEMNT ROAM file.
final class AGFitTrimPointsTests: XCTestCase {

	private var messages: [AGFitMessage] = []
	private var records: [Int] = []

	override func setUpWithError() throws {
		let url = try XCTUnwrap(URL.fitURL(name: AGFitRoundTripTests.elemntFileName, ext: "fit"))
		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true)
		reader.read()
		messages = reader.messages
		records = messages.indices.filter { messages[$0].kind == .record }
	}

	func testTrimPointsHaveOnePointForEachRecord() throws {
		let points = AGFitTrimmer().trimPoints(in: messages)
		XCTAssertEqual(points.map(\.messageIndex), records)
		XCTAssertEqual(points.first?.elapsed, 0)

		let lastRecord = try XCTUnwrap(AGFitRecord(messages[records[records.count - 1]]))
		let firstDate = try XCTUnwrap(AGFitRecord(messages[records[0]])?.timestamp)
		let last = try XCTUnwrap(points.last)
		XCTAssertEqual(last.elapsed, try XCTUnwrap(lastRecord.timestamp).timeIntervalSince(firstDate), accuracy: 0.01)
		XCTAssertEqual(try XCTUnwrap(last.distance), try XCTUnwrap(lastRecord.distance?.value), accuracy: 0.01)
		XCTAssertTrue(points.contains(where: \.hasPosition))
	}

	func testRecordFactorySetsPosition() throws {
		let message = AGFitMessage.record(timestamp: Date(), latitude: -41.29, longitude: 174.78)
		let point = try XCTUnwrap(AGFitTrimmer().trimPoints(in: [message]).first)
		XCTAssertEqual(try XCTUnwrap(point.latitude), -41.29, accuracy: 0.000_01)
		XCTAssertEqual(try XCTUnwrap(point.longitude), 174.78, accuracy: 0.000_01)
	}

	func testDiscardEditsReadsTheFileAgain() throws {
		let url = try XCTUnwrap(URL.fitURL(name: AGFitRoundTripTests.elemntFileName, ext: "fit"))
		let viewModel = AGRawFitViewModel()
		messages.forEach { viewModel.handleFitMessage(message: $0) }
		let firstDistance = AGFitTrimmer().trimPoints(in: messages)[records.count / 2].distance
		_ = try viewModel.trim(keepStart: records[records.count / 2], keepEnd: nil, profile: nil, ftp: nil).get()

		XCTAssertTrue(viewModel.discardEdits(reloadingFrom: url))

		XCTAssertFalse(viewModel.hasEditedChanges)
		XCTAssertEqual(viewModel.editCount, 2)
		XCTAssertEqual(viewModel.allFitMessages.count, messages.count)
		XCTAssertEqual(viewModel.trimPoints[records.count / 2].distance, firstDistance,
					   "The distance is not rebased any more")
	}

		func testFileIdFactoryMakesAnActivityFileId() {
		let message = AGFitMessage.fileId(timeCreated: Date(timeIntervalSince1970: 1_764_000_000))
		XCTAssertEqual(message.kind, .fileId)
		XCTAssertEqual(message.rawNumericValue(for: 0), 4, "Type 4 is activity")
	}

		func testViewModelCountsEdits() throws {
		let viewModel = AGRawFitViewModel()
		messages.forEach { viewModel.handleFitMessage(message: $0) }
		XCTAssertEqual(viewModel.editCount, 0)

		_ = try viewModel.trim(keepStart: records[records.count / 2], keepEnd: nil, profile: nil, ftp: nil).get()

		XCTAssertEqual(viewModel.editCount, 1)
		XCTAssertTrue(viewModel.hasEditedChanges)
		XCTAssertEqual(viewModel.trimPoints.count, records.count - records.count / 2)
	}
}
