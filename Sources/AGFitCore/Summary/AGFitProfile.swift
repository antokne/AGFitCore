//
//  AGFitProfile.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 28/11/26.
//

import Foundation
import FitDataProtocol
import AntMessageProtocol

/// The body values that the calorie calculation needs.
public struct AGFitProfile: Equatable, Codable {

	public enum Sex: String, Codable, CaseIterable {
		case male
		case female
	}

	/// Age in years.
	public var age: Double

	/// Body weight in kilograms.
	public var weightKg: Double

	public var sex: Sex

	public init(age: Double, weightKg: Double, sex: Sex) {
		self.age = age
		self.weightKg = weightKg
		self.sex = sex
	}

	/// Makes a profile from a FIT User Profile message (3).
	///
	/// - Parameter userProfile: The message.
	/// - Returns: nil if the message does not have an age, a weight and a gender.
	public init?(userProfile: UserProfileMessage) {
		// The FIT age field is in years.
		guard let age = userProfile.age?.value,
			  let weight = userProfile.weight?.converted(to: .kilograms).value,
			  let gender = userProfile.gender else {
			return nil
		}
		switch gender {
		case .male:
			sex = .male
		case .female:
			sex = .female
		default:
			return nil
		}
		self.age = age
		self.weightKg = weight
	}
}
