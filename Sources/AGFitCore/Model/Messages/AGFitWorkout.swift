//
//  AGFitWorkout.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

/// The typed message for a Workout message (26).
public struct AGFitWorkout {
	public let message: AGFitMessage
	let workout: WorkoutMessage

	/// The typed message for `message`, or nil when it is not a Workout message.
	public init?(_ message: AGFitMessage) {
		guard let workout = message.fitMessage as? WorkoutMessage else { return nil }
		self.message = message
		self.workout = workout
	}
}

// MARK: - Fields for the message text

extension AGFitWorkout {

	var workoutName: String? {
		workout.workoutName
	}

	var sport: AGFitEnumValue? {
		workout.sport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}

	var subSport: AGFitEnumValue? {
		workout.subSport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}

	var poolLength: Measurement<UnitLength>? {
		workout.poolLength
	}

	var poolLengthUnit: AGFitEnumValue? {
		workout.poolLengthUnit.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}

	var numberOfValidSteps: UInt16? {
		workout.numberOfValidSteps
	}
}
