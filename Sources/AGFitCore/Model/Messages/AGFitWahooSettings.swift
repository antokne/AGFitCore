//
//  AGFitWahooSettings.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 3/12/26.
//

import Foundation

/// Reads the Wahoo ELEMNT settings message (65284). Wahoo does not document this message.
///
/// Each message holds one setting:
/// - field 3: the group,
/// - field 2: the key,
/// - field 0: the value.
///
/// Group 0 holds the rider profile. Confirmed in the ELEMNT ROAM test file, with the rider's known values:
/// - key 0: FTP in watts (275: the FTP in the rider's ELEMNT app, and the Session threshold_power),
/// - key 1: body weight in kilograms (70: the weight in the rider's ELEMNT app).
///
/// The other keys are not confirmed. For example key 20 (1.79) is possibly the height in meters.
public enum AGFitWahooSettings {

	/// The global message number.
	public static let messageNumber: UInt16 = 65_284

	static let valueFieldNumber: UInt8 = 0
	static let keyFieldNumber: UInt8 = 2
	static let groupFieldNumber: UInt8 = 3

	/// The group of the rider profile.
	static let profileGroup = 0.0
	/// The key of the FTP in watts, in `profileGroup`.
	static let ftpKey = 0.0
	/// The key of the body weight in kilograms, in `profileGroup`.
	static let weightKey = 1.0

	/// The FTP in watts, from group 0, key 0.
	///
	/// - Parameter messages: All messages of the file.
	/// - Returns: Nil when the file has no such setting, or the value is not more than 0.
	public static func ftp(messages: [AGFitMessage]) -> Double? {
		value(group: profileGroup, key: ftpKey, messages: messages).flatMap { $0 > 0 ? $0 : nil }
	}

	/// The body weight in kilograms, from group 0, key 1.
	///
	/// - Parameter messages: All messages of the file.
	/// - Returns: Nil when the file has no such setting, or the value is not more than 0.
	public static func weightKg(messages: [AGFitMessage]) -> Double? {
		value(group: profileGroup, key: weightKey, messages: messages).flatMap { $0 > 0 ? $0 : nil }
	}

	/// The value of a setting, or nil when the file does not have it.
	static func value(group: Double, key: Double, messages: [AGFitMessage]) -> Double? {
		messages.lazy
			.filter { $0.globalNumber == messageNumber }
			.first {
				$0.rawNumericValue(for: groupFieldNumber) == group && $0.rawNumericValue(for: keyFieldNumber) == key
			}?
			.rawNumericValue(for: valueFieldNumber)
	}
}
