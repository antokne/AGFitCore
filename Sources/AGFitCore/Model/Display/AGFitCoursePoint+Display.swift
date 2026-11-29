//
//  AGFitCoursePoint+Display.swift
//  AGFitCore
//
//  Moved from CoursePointMessage+SpecificAdditions.swift (created by Antony Gardiner, 27/01/23).
//

import Foundation
import FitnessUnits

extension AGFitCoursePoint: AGFitMessageDisplay {
	var messageName: String {
		"CoursePoint"
	}

	var nameValues: [NameValueUnitType] {
		var result: [NameValueUnitType] = []

		if let timestamp = timestamp?.timeIntervalSince1970 {
			result.append(NameValueUnitType(name: "timestamp", value: "\(Int(timestamp))", unit: "s"))
		}
		if let pointType {
			result.append(NameValueUnitType(name: "type", value: pointType.name))
		}
		if let name {
			result.append(NameValueUnitType(name: "Name", value: name))
		}
		if let lat = latitude?.converted(to: .degrees).value {
			result.append(NameValueUnitType(name: "lat", value: String(format: "%.4f", lat), unit: "º"))
		}
		if let lon = longitude?.converted(to: .degrees).value {
			result.append(NameValueUnitType(name: "lon", value: String(format: "%.4f", lon), unit: "º"))
		}
		if let distMeasurement = distance {
			result.append(NameValueUnitType(name: "dist", value: formatter.formatUnitValue(measurement: distMeasurement, usingProvidedUnit: false, withDecimalPoints: 0)))
		}
		if let messageIndex {
			result.append(NameValueUnitType(name: "messageIndex", value: "\(messageIndex)"))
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
