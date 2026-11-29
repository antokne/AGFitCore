//
//  AGFitPowerZone+Display.swift
//  AGFitCore
//
//  Moved from PowerZoneMessage+SpecificAdditions.swift (created by Antony Gardiner, 27/01/23).
//

import Foundation
import FitnessUnits

extension AGFitPowerZone: AGFitMessageDisplay {
	var messageName: String {
		"PwrZone"
	}

	var nameValues: [NameValueUnitType] {
		var result: [NameValueUnitType] = []

		if let name {
			result.append(NameValueUnitType(name: "Name", value: name))
		}
		if let messageIndex {
			result.append(NameValueUnitType(name: "index", value: String(messageIndex)))
		}
		if let highLevel {
			result.append(NameValueUnitType(name: "High", value: formatter.formatUnitValue(measurement: highLevel)))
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
