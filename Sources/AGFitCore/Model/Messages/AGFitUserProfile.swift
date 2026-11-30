//
//  AGFitUserProfile.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK

/// The typed message for an User Profile message (3).
public struct AGFitUserProfile: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let userProfile: UserProfileMessage?

	/// The typed message for `message`, or nil when it is not an User Profile message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .userProfile else { return nil }
		self.message = message
		self.userProfile = message.fitMessage as? UserProfileMessage
	}

	/// The age in years.
	var age: Double? {
		userProfile?.age?.value ?? garmin?.double(UserProfileMesg.ageFieldNum)
	}

	/// The weight in kilograms.
	var weightKg: Double? {
		userProfile?.weight?.converted(to: .kilograms).value ?? garmin?.double(UserProfileMesg.weightFieldNum)
	}

	/// The sex for the calorie calculation, or nil when the gender is not male or female.
	var sex: AGFitProfile.Sex? {
		if let userProfile {
			return switch userProfile.gender {
			case .some(.male): .male
			case .some(.female): .female
			default: nil
			}
		}
		return switch garmin?.integer(UserProfileMesg.genderFieldNum, as: UInt8.self) {
		case Gender.male.rawValue: .male
		case Gender.female.rawValue: .female
		default: nil
		}
	}
}
