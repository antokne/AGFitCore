//
//  AGFitWahooSettingsTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 3/12/26.
//

import XCTest
@testable import AGFitCore

final class AGFitWahooSettingsTests: XCTestCase {

	private func read(_ name: String) throws -> [AGFitMessage] {
		let reader = AGFitReader(fileUrl: try XCTUnwrap(URL.fitURL(name: name, ext: "fit")), keepsUnknownMessages: true)
		reader.read()
		return reader.messages
	}

	/// The rider of the ELEMNT ROAM test file weighs 70 kg and has an FTP of 275 W.
	func testElemntProfileSettings() throws {
		let messages = try read(AGFitRoundTripTests.elemntFileName)
		XCTAssertEqual(AGFitWahooSettings.weightKg(messages: messages), 70)
		XCTAssertEqual(AGFitWahooSettings.ftp(messages: messages), 275)
	}

	/// A Garmin file has no 65284 message.
	func testGarminFileHasNoWahooWeight() throws {
		XCTAssertNil(AGFitWahooSettings.weightKg(messages: try read(AGFitSummaryRebuilderTests.garminFileName)))
	}
}
