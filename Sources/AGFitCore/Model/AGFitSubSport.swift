//
//  AGFitSubSport.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import AntMessageProtocol

/// The FIT `sub_sport` value of a message.
///
/// The type keeps all values of the profile, also values that do not have a static member here.
public struct AGFitSubSport: RawRepresentable, Hashable, Sendable {
	public let rawValue: UInt8

	public init(rawValue: UInt8) {
		self.rawValue = rawValue
	}

	public static let generic = AGFitSubSport(rawValue: 0)
	public static let treadmill = AGFitSubSport(rawValue: 1)
	public static let street = AGFitSubSport(rawValue: 2)
	public static let trail = AGFitSubSport(rawValue: 3)
	public static let track = AGFitSubSport(rawValue: 4)
	public static let spin = AGFitSubSport(rawValue: 5)
	public static let indoorCycling = AGFitSubSport(rawValue: 6)
	public static let road = AGFitSubSport(rawValue: 7)
	public static let mountain = AGFitSubSport(rawValue: 8)
	public static let downhill = AGFitSubSport(rawValue: 9)
	public static let recumbent = AGFitSubSport(rawValue: 10)
	public static let cyclocross = AGFitSubSport(rawValue: 11)
	public static let handCycling = AGFitSubSport(rawValue: 12)
	public static let trackCycling = AGFitSubSport(rawValue: 13)
	public static let virtualActivity = AGFitSubSport(rawValue: 58)
	public static let gravelCycling = AGFitSubSport(rawValue: 46)

	/// The fork value, or nil for a value that the fork does not know.
	var subSport: SubSport? {
		SubSport(rawValue: rawValue)
	}
}
