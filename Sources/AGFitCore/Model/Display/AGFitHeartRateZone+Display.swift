//
//  AGFitHeartRateZone+Display.swift
//  AGFitCore
//
//  Moved from HeartRateZoneMessage+SpecificAdditions.swift (created by Antony Gardiner, 27/01/23).
//

import Foundation
import FitnessUnits

extension AGFitHeartRateZone: AGFitMessageDisplay {
	var messageName: String {
		"HRZone"
	}

	var nameValues: [NameValueUnitType] {
		var result: [NameValueUnitType] = []

		if let name {
			result.append(NameValueUnitType(name: "Name", value: name))
		}
		if let messageIndex {
			result.append(NameValueUnitType(name: "index", value: String(messageIndex)))
		}
		if let heartRate {
			result.append(NameValueUnitType(name: "High", value: formatter.formatUnitValue(measurement: heartRate)))
		}
		return result
	}

	func specificMessageIsValid() -> Bool {
		true
	}

	var specificInvalidReason: String {
		let message: String = ""

		return message
	}

}
