//
//  AGFitWorkout.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Workout message (26).
public struct AGFitWorkout: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not a Workout message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .workout else { return nil }
		self.message = message
	}
}

// MARK: - Fields for the message text

extension AGFitWorkout {

	var workoutName: String? {
		garmin.string(WorkoutMesg.wktNameFieldNum)
	}

	var sport: AGFitEnumValue? {
		garmin.enumValue(WorkoutMesg.sportFieldNum, name: AGFitGarminNames.sport)
	}

	var subSport: AGFitEnumValue? {
		garmin.enumValue(WorkoutMesg.subSportFieldNum, name: AGFitGarminNames.subSport)
	}

	var poolLength: Measurement<UnitLength>? {
		garmin.measurement(WorkoutMesg.poolLengthFieldNum)
	}

	var poolLengthUnit: AGFitEnumValue? {
		garmin.enumValue(WorkoutMesg.poolLengthUnitFieldNum, name: AGFitGarminNames.displayMeasure)
	}

	var numberOfValidSteps: UInt16? {
		garmin.integer(WorkoutMesg.numValidStepsFieldNum, as: UInt16.self)
	}
}
