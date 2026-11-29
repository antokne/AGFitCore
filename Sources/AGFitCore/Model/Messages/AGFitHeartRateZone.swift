//
//  AGFitHeartRateZone.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

/// The typed message for a Heart Rate Zone message (8).
public struct AGFitHeartRateZone {
	public let message: AGFitMessage
	let heartRateZone: HeartRateZoneMessage

	/// The typed message for `message`, or nil when it is not a Heart Rate Zone message.
	public init?(_ message: AGFitMessage) {
		guard let heartRateZone = message.fitMessage as? HeartRateZoneMessage else { return nil }
		self.message = message
		self.heartRateZone = heartRateZone
	}
}

// MARK: - Fields for the message text

extension AGFitHeartRateZone {

	var name: String? {
		heartRateZone.name
	}

	var messageIndex: UInt16? {
		heartRateZone.messageIndex?.index
	}

	var heartRate: Measurement<UnitCadence>? {
		heartRateZone.heartRate
	}
}
