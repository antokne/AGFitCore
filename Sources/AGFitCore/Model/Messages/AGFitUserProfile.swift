//
//  AGFitUserProfile.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK

/// The typed message for an User Profile message (3).
public struct AGFitUserProfile: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not an User Profile message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .userProfile else { return nil }
		self.message = message
	}

	/// The age in years.
	var age: Double? {
		garmin.double(UserProfileMesg.ageFieldNum)
	}

	/// The weight in kilograms.
	var weightKg: Double? {
		garmin.double(UserProfileMesg.weightFieldNum)
	}

	/// The sex for the calorie calculation, or nil when the gender is not male or female.
	var sex: AGFitProfile.Sex? {
		switch garmin.integer(UserProfileMesg.genderFieldNum, as: UInt8.self) {
		case Gender.male.rawValue: .male
		case Gender.female.rawValue: .female
		default: nil
		}
	}

}
