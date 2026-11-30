//
//  AGFitGoldenGarminConversionTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import XCTest
@testable import AGFitCore

/// The Paused Record conversions of `AGFitGoldenConversionTests` with the Garmin backend (migration plan, Phase 4).
///
/// Each test compares the result with the fork snapshot `conversion-<case>.json` and records the list of
/// differences in `Snapshots/garmin-differences/conversion-<case>.txt`. See `AGFitGoldenGarminTests`.
final class AGFitGoldenGarminConversionTests: XCTestCase {

	private var savedEnvironment: AGFitGoldenEnvironment.Saved?
	private var reader: AGFitReader!
	/// The Paused Record indices of the largest pause run (1,522 Paused Records).
	private var pausedInRun: [Int] = []

	override func setUpWithError() throws {
		savedEnvironment = AGFitGoldenEnvironment.pin()
		reader = try AGFitFixture.elemntRoam.read(backend: .garmin)
		// The pause runs of the fork messages: both backends give the messages in the same order.
		let runs = AGFitPausedRecordConverterTests.pauseRuns(in: try AGFitFixture.elemntRoam.read().fitMessages)
		let paused = runs.map { run in (run.start...run.end).filter { reader.messages[$0].kind == .pausedRecord } }
		pausedInRun = try XCTUnwrap(paused.max { $0.count < $1.count })
		XCTAssertEqual(pausedInRun.count, 1_522)
	}

	override func tearDown() {
		savedEnvironment?.restore()
	}

	func testConvertWholeRun() throws {
		try assertDifferences(IndexSet(integersIn: pausedInRun[0]...pausedInRun[pausedInRun.count - 1]), name: "whole-run")
	}

	func testConvertStartOfRun() throws {
		try assertDifferences(IndexSet(integersIn: pausedInRun[0]...pausedInRun[99]), name: "start-of-run")
	}

	func testConvertMiddleOfRun() throws {
		try assertDifferences(IndexSet(integersIn: pausedInRun[200]...pausedInRun[299]), name: "middle-of-run")
	}

	func testConvertEndOfRun() throws {
		let count = pausedInRun.count
		try assertDifferences(IndexSet(integersIn: pausedInRun[count - 100]...pausedInRun[count - 1]), name: "end-of-run")
	}

	private func assertDifferences(_ selection: IndexSet, name: String, line: UInt = #line) throws {
		let model = AGRawFitViewModel()
		reader.messages.forEach(model.handleFitMessage)
		model.keepFieldDescriptions(of: reader)

		let conversion = try model.convertPausedRecords(rows: selection, profile: nil, ftp: nil).get()
		XCTAssertTrue(model.allFitMessages.allSatisfy { $0.backend == .garmin }, line: line)
		let garmin = AGFitGoldenConversionSnapshot(conversion: conversion, messages: model.allFitMessages, selection: selection)

		let snapshotName = "conversion-" + name
		let forkURL = AGFitGoldenStore.folder.appending(path: snapshotName + ".json")
		let fork = try JSONDecoder().decode(AGFitGoldenConversionSnapshot.self, from: Data(contentsOf: forkURL))
		if fork.environment != garmin.environment {
			throw XCTSkip("\(snapshotName): the snapshot uses \(fork.environment), but this run uses \(garmin.environment).")
		}
		try AGFitGoldenGarminTests.assertDifferenceList(garmin.differences(from: fork), name: snapshotName, line: line)
	}
}
