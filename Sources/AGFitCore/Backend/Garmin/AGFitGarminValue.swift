//
//  AGFitGarminValue.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation

/// Changes the values that the Garmin FIT SDK gives (`Any`) to Swift values and to text.
enum AGFitGarminValue {

	/// The FIT epoch (1989-12-31 00:00:00 UTC) in seconds since 1970.
	static let fitEpoch: TimeInterval = 631_065_600

	/// A number of any integer or float type as a `Double`. Nil for other values.
	static func double(_ value: Any) -> Double? {
		switch value {
		case let value as Double: value
		case let value as Float: Double(value)
		case let value as UInt8: Double(value)
		case let value as Int8: Double(value)
		case let value as UInt16: Double(value)
		case let value as Int16: Double(value)
		case let value as UInt32: Double(value)
		case let value as Int32: Double(value)
		case let value as UInt64: Double(value)
		case let value as Int64: Double(value)
		case let value as Int: Double(value)
		case let value as UInt: Double(value)
		default: nil
		}
	}

	/// The date of a FIT time value: seconds since the FIT epoch.
	static func date(_ seconds: Double) -> Date {
		Date(timeIntervalSince1970: fitEpoch + seconds)
	}

	/// The FIT time value of a date: whole seconds since the FIT epoch.
	static func fitTime(_ date: Date) -> UInt32 {
		UInt32(clamping: Int64((date.timeIntervalSince1970 - fitEpoch).rounded(.down)))
	}

	/// A value as text: a whole number with no decimal point, else the number or the string.
	static func text(_ value: Any) -> String {
		if let number = double(value) {
			return number == number.rounded() && abs(number) < 1e15 ? String(Int64(number)) : String(number)
		}
		return "\(value)"
	}

	/// A PascalCase profile name in snake case, for example "HeartRate" to "heart_rate".
	static func snakeCase(_ name: String) -> String {
		var result = ""
		for (index, character) in name.enumerated() {
			if character.isUppercase {
				if index > 0 {
					result += "_"
				}
				result += character.lowercased()
			} else {
				result.append(character)
			}
		}
		return result
	}
}
