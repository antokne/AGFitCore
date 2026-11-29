//
//  AGFitGoldenEnvironment.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import AGCore

/// The settings that change the formatted text in a golden snapshot.
///
/// `AGFormatter` uses the locale of the process for units and numbers. A test cannot change that locale.
/// Thus a snapshot records the locale, and a test skips the comparison when the locale is different.
/// The time zone is set for each test, so the time zone does not change the result.
struct AGFitGoldenEnvironment: Codable, Equatable {

	/// The time zone that the golden tests use.
	static let timeZoneIdentifier = "UTC"

	var locale: String
	var measurementSystem: String
	var timeZone: String

	static var current: AGFitGoldenEnvironment {
		AGFitGoldenEnvironment(locale: Locale.current.identifier,
							   measurementSystem: Locale.current.measurementSystem.identifier,
							   timeZone: timeZoneIdentifier)
	}

	/// Sets the time zone of the process and of the shared formatter. Call `restore` after the test.
	static func pin() -> Saved {
		let saved = Saved(processTimeZone: NSTimeZone.default, formatterTimeZone: AGFormatter.sharedFormatter.timeZone)
		let zone = TimeZone(identifier: timeZoneIdentifier) ?? .gmt
		NSTimeZone.default = zone
		AGFormatter.sharedFormatter.timeZone = zone
		return saved
	}

	/// The time zones before `pin()`.
	struct Saved {
		let processTimeZone: TimeZone
		let formatterTimeZone: TimeZone

		func restore() {
			NSTimeZone.default = processTimeZone
			AGFormatter.sharedFormatter.timeZone = formatterTimeZone
		}
	}
}
