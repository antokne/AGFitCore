//
//  AGFitHeartRateZone.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Heart Rate Zone message (8).
public struct AGFitHeartRateZone: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let heartRateZone: HeartRateZoneMessage?

	/// The typed message for `message`, or nil when it is not a Heart Rate Zone message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .heartRateZone else { return nil }
		self.message = message
		self.heartRateZone = message.fitMessage as? HeartRateZoneMessage
	}
}

// MARK: - Fields for the message text

extension AGFitHeartRateZone {

	var name: String? {
		heartRateZone?.name ?? garmin?.string(HrZoneMesg.nameFieldNum)
	}

	var messageIndex: UInt16? {
		heartRateZone?.messageIndex?.index ?? garmin?.integer(HrZoneMesg.messageIndexFieldNum, as: UInt16.self)
	}

	var heartRate: Measurement<UnitCadence>? {
		heartRateZone?.heartRate ?? garmin?.measurement(HrZoneMesg.highBpmFieldNum)
	}
}
