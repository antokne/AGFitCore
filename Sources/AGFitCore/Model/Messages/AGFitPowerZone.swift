//
//  AGFitPowerZone.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Power Zone message (9).
public struct AGFitPowerZone: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not a Power Zone message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .powerZone else { return nil }
		self.message = message
	}
}

// MARK: - Fields for the message text

extension AGFitPowerZone {

	var name: String? {
		garmin.string(PowerZoneMesg.nameFieldNum)
	}

	var messageIndex: UInt16? {
		garmin.integer(PowerZoneMesg.messageIndexFieldNum, as: UInt16.self)
	}

	var highLevel: Measurement<UnitPower>? {
		garmin.measurement(PowerZoneMesg.highValueFieldNum)
	}
}
