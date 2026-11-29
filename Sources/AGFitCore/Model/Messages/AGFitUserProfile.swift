//
//  AGFitUserProfile.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol

/// The typed message for an User Profile message (3).
public struct AGFitUserProfile {
	public let message: AGFitMessage
	let userProfile: UserProfileMessage

	/// The typed message for `message`, or nil when it is not an User Profile message.
	public init?(_ message: AGFitMessage) {
		guard let userProfile = message.fitMessage as? UserProfileMessage else { return nil }
		self.message = message
		self.userProfile = userProfile
	}

	/// The age in years.
	var age: Double? {
		userProfile.age?.value
	}

	/// The weight in kilograms.
	var weightKg: Double? {
		userProfile.weight?.converted(to: .kilograms).value
	}

	/// The sex for the calorie calculation, or nil when the gender is not male or female.
	var sex: AGFitProfile.Sex? {
		switch userProfile.gender {
		case .some(.male): .male
		case .some(.female): .female
		default: nil
		}
	}
}
