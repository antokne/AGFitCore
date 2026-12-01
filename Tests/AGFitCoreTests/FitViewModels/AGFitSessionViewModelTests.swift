//
//  AGFitSessionViewModelTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 2/12/26.
//

import XCTest
@testable import AGFitCore

/// Tests the summary card text of the power metrics.
final class AGFitSessionViewModelTests: XCTestCase {

	/// TSS, IF and VI are numbers with no unit. They must not be empty text.
	func testPowerMetricsWithoutUnitShowTheirValues() {
		let session = AGFitSession(averagePower: 200,
								   normalizedPower: 210,
								   trainingStressScore: 70.5,
								   intensityFactor: 0.84)
		let model = AGFitSessionViewModel(with: session)

		XCTAssertEqual(model.tssFormatted, AGFitSessionViewModel.formatNumber(70.5, fractionDigits: 0))
		XCTAssertEqual(model.ifFormatted, AGFitSessionViewModel.formatNumber(0.84, fractionDigits: 2))
		XCTAssertEqual(model.viFormatted, AGFitSessionViewModel.formatNumber(1.05, fractionDigits: 2))
		XCTAssertFalse(model.tssFormatted.isEmpty)
	}

	func testFormatNumber() {
		let tss = 70.5.formatted(.number.precision(.fractionLength(0)))
		let intensityFactor = 0.761.formatted(.number.precision(.fractionLength(2)))
		XCTAssertEqual(AGFitSessionViewModel.formatNumber(70.5, fractionDigits: 0), tss)
		XCTAssertEqual(AGFitSessionViewModel.formatNumber(0.761, fractionDigits: 2), intensityFactor)
	}


	func testMissingMetricsShowAQuestionMark() {
		let model = AGFitSessionViewModel(with: AGFitSession())
		XCTAssertEqual(model.tssFormatted, "?")
		XCTAssertEqual(model.ifFormatted, "?")
		XCTAssertEqual(model.viFormatted, "?")
	}
}
