//
//  AGFitGoldenConversionTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import XCTest
import FitDataProtocol
@testable import AGFitCore

/// Golden tests for the Paused Record conversion of the ELEMNT ROAM file (migration plan, Phase 1, step 6).
///
/// Each test converts a part of the largest pause run as the app does (`AGRawFitViewModel.convertPausedRecords`,
/// with the profile and FTP of the file). Then it compares the result with `Golden/Snapshots/conversion-<case>.json`.
final class AGFitGoldenConversionTests: XCTestCase {

	private var savedEnvironment: AGFitGoldenEnvironment.Saved?
	private var reader: AGFitReader!
	/// The Paused Record indices of the largest pause run (1,522 Paused Records).
	private var pausedInRun: [Int] = []

	override func setUpWithError() throws {
		savedEnvironment = AGFitGoldenEnvironment.pin()
		reader = try AGFitFixture.elemntRoam.read()
		let runs = AGFitPausedRecordConverterTests.pauseRuns(in: reader.messages)
		let paused = runs.map { run in (run.start...run.end).filter { reader.messages[$0] is PausedMessage } }
		pausedInRun = try XCTUnwrap(paused.max { $0.count < $1.count })
		XCTAssertEqual(pausedInRun.count, 1_522)
	}

	override func tearDown() {
		savedEnvironment?.restore()
	}

	func testConvertWholeRun() throws {
		try assertGolden(IndexSet(integersIn: pausedInRun[0]...pausedInRun[pausedInRun.count - 1]), name: "whole-run")
	}

	func testConvertStartOfRun() throws {
		try assertGolden(IndexSet(integersIn: pausedInRun[0]...pausedInRun[99]), name: "start-of-run")
	}

	func testConvertMiddleOfRun() throws {
		try assertGolden(IndexSet(integersIn: pausedInRun[200]...pausedInRun[299]), name: "middle-of-run")
	}

	func testConvertEndOfRun() throws {
		let count = pausedInRun.count
		try assertGolden(IndexSet(integersIn: pausedInRun[count - 100]...pausedInRun[count - 1]), name: "end-of-run")
	}

	private func assertGolden(_ selection: IndexSet, name: String, line: UInt = #line) throws {
		let model = AGRawFitViewModel()
		reader.messages.forEach(model.handleFitMessage)
		model.fieldDescriptions = reader.fieldDescriptions

		let conversion = try model.convertPausedRecords(rows: selection, profile: nil, ftp: nil).get()
		let snapshot = AGFitGoldenConversionSnapshot(conversion: conversion,
													 messages: model.allFitMessages,
													 selection: selection)
		try AGFitGoldenStore.assertMatches(snapshot, name: "conversion-" + name, line: line)
	}
}
