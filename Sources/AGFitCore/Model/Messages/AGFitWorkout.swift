//
//  AGFitWorkout.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Workout message (26).
public struct AGFitWorkout: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let workout: WorkoutMessage?

	/// The typed message for `message`, or nil when it is not a Workout message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .workout else { return nil }
		self.message = message
		self.workout = message.fitMessage as? WorkoutMessage
	}
}

// MARK: - Fields for the message text

extension AGFitWorkout {

	var workoutName: String? {
		workout?.workoutName ?? garmin?.string(WorkoutMesg.wktNameFieldNum)
	}

	var sport: AGFitEnumValue? {
		workout?.sport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(WorkoutMesg.sportFieldNum, name: AGFitGarminNames.sport)
	}

	var subSport: AGFitEnumValue? {
		workout?.subSport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(WorkoutMesg.subSportFieldNum, name: AGFitGarminNames.subSport)
	}

	var poolLength: Measurement<UnitLength>? {
		workout?.poolLength ?? garmin?.measurement(WorkoutMesg.poolLengthFieldNum)
	}

	var poolLengthUnit: AGFitEnumValue? {
		workout?.poolLengthUnit.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(WorkoutMesg.poolLengthUnitFieldNum, name: AGFitGarminNames.displayMeasure)
	}

	var numberOfValidSteps: UInt16? {
		workout?.numberOfValidSteps ?? garmin?.integer(WorkoutMesg.numValidStepsFieldNum, as: UInt16.self)
	}
}
