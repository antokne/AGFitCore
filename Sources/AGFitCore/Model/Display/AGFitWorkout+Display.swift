//
//  AGFitWorkout+Display.swift
//  AGFitCore
//
//  Moved from WorkoutMessage+SpecificAdditions.swift (created by Antony Gardiner, 27/01/23).
//

import Foundation
import FitnessUnits

extension AGFitWorkout: AGFitMessageDisplay {
	var messageName: String {
		"Workout"
	}

	var nameValues: [NameValueUnitType] {
		var result: [NameValueUnitType] = []

		if let workoutName {
			result.append(NameValueUnitType(name: "Name", value: workoutName))
		}
		if let sport {
			result.append(NameValueUnitType(name: "sport", value: "\(sport.rawValue) \(sport.name)"))
		}
		if let subSport {
			result.append(NameValueUnitType(name: "subSport", value: "\(subSport.rawValue) \(subSport.name)"))
		}
		if let poolLength, let poolLengthUnit {
			result.append(NameValueUnitType(name: "poolLen", value: formatter.formatUnitValue(measurement: poolLength), unit: poolLengthUnit.name))
		}
		if let numberOfValidSteps {
			result.append(NameValueUnitType(name: "ValSteps", value: "\(numberOfValidSteps)"))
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
