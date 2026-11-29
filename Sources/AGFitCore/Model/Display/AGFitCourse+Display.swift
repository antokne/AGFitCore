//
//  AGFitCourse+Display.swift
//  AGFitCore
//
//  Moved from CourseMessage+SpecificAdditions.swift (created by Antony Gardiner, 27/01/23).
//

import Foundation
import FitnessUnits

extension AGFitCourse: AGFitMessageDisplay {
	var messageName: String {
		"Course"
	}

	var nameValues: [NameValueUnitType] {
		var result: [NameValueUnitType] = []

		if let name {
			result.append(NameValueUnitType(name: "Name", value: name))
		}
		if let capabilities {
			result.append(NameValueUnitType(name: "Capabilities", value: "\(capabilities.rawValue)"))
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
