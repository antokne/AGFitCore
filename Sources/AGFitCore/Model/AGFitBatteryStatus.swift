//
//  AGFitBatteryStatus.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import AntMessageProtocol

/// The FIT `battery_status` value of a Device Info message.
public struct AGFitBatteryStatus: RawRepresentable, Hashable, Sendable {
	public let rawValue: UInt8

	public init(rawValue: UInt8) {
		self.rawValue = rawValue
	}

	public static let new = AGFitBatteryStatus(rawValue: 1)
	public static let good = AGFitBatteryStatus(rawValue: 2)
	// The FIT profile name is "ok".
	// swiftlint:disable:next identifier_name
	public static let ok = AGFitBatteryStatus(rawValue: 3)
	public static let low = AGFitBatteryStatus(rawValue: 4)
	public static let critical = AGFitBatteryStatus(rawValue: 5)
	public static let charging = AGFitBatteryStatus(rawValue: 6)
	public static let unknown = AGFitBatteryStatus(rawValue: 7)

	/// The value for the fork, or nil for a value that the fork does not know.
	var batteryStatus: BatteryStatus? {
		BatteryStatus(rawValue: rawValue)
	}
}
