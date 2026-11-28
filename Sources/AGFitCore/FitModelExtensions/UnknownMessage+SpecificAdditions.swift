//
//  UnknownMessage+SpecificAdditions.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 28/11/26.
//

import Foundation
import FitDataProtocol

extension UnknownMessage: FitMessageSpecificAdditions {

	public var messageName: String {
		"Unknown \(messageNumber)"
	}

	/// The raw fields: the number value when the field holds one number, or the bytes as hex.
	public var nameValues: [NameValueUnitType] {
		fieldNumbers.map { fieldNumber in
			let value: String
			if let number = rawNumericValue(for: fieldNumber) {
				value = number == number.rounded() ? String(Int64(number)) : String(number)
			} else {
				value = "0x" + (rawData(for: fieldNumber) ?? Data()).map { String(format: "%02X", $0) }.joined()
			}
			return NameValueUnitType(name: "f\(fieldNumber)", value: value)
		}
	}

	public func specificMessageIsValid() -> Bool {
		true
	}

	public var specificInvalidReason: String {
		""
	}
}
