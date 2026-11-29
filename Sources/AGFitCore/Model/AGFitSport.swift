//
//  AGFitSport.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import AntMessageProtocol

/// The FIT `sport` value of a message.
///
/// The type keeps all values of the profile, also values that do not have a static member here.
public struct AGFitSport: RawRepresentable, Hashable, Sendable {
	public let rawValue: UInt8

	public init(rawValue: UInt8) {
		self.rawValue = rawValue
	}

	public static let generic = AGFitSport(rawValue: 0)
	public static let running = AGFitSport(rawValue: 1)
	public static let cycling = AGFitSport(rawValue: 2)
	public static let swimming = AGFitSport(rawValue: 5)
	public static let training = AGFitSport(rawValue: 10)

	/// The fork value, or nil for a value that the fork does not know.
	var sport: Sport? {
		Sport(rawValue: rawValue)
	}
}
