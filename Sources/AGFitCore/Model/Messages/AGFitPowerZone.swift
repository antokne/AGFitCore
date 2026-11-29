//
//  AGFitPowerZone.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

/// The typed message for a Power Zone message (9).
public struct AGFitPowerZone {
	public let message: AGFitMessage
	let powerZone: PowerZoneMessage

	/// The typed message for `message`, or nil when it is not a Power Zone message.
	public init?(_ message: AGFitMessage) {
		guard let powerZone = message.fitMessage as? PowerZoneMessage else { return nil }
		self.message = message
		self.powerZone = powerZone
	}
}

// MARK: - Fields for the message text

extension AGFitPowerZone {

	var name: String? {
		powerZone.name
	}

	var messageIndex: UInt16? {
		powerZone.messageIndex?.index
	}

	var highLevel: Measurement<UnitPower>? {
		powerZone.highLevel
	}
}
