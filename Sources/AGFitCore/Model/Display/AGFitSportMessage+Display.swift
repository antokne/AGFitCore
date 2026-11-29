//
//  AGFitSportMessage+Display.swift
//  AGFitCore
//
//  Moved from SportMessage+SpecificAdditions.swift (created by Antony Gardiner, 27/01/23).
//

import Foundation
import FitnessUnits

extension AGFitSportMessage: AGFitMessageDisplay {
	var messageName: String {
		"Sport"
	}

	var nameValues: [NameValueUnitType] {
		var result: [NameValueUnitType] = []

		if let name {
			result.append(NameValueUnitType(name: "name", value: name))
		}
		if let sport {
			result.append(NameValueUnitType(name: "sport", value: "\(sport.rawValue) \(sport.name)"))
		}
		if let subSport {
			result.append(NameValueUnitType(name: "subSport", value: "\(subSport.rawValue) \(subSport.name)"))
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
