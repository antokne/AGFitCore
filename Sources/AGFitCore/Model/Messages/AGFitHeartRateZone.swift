//
//  AGFitHeartRateZone.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Heart Rate Zone message (8).
public struct AGFitHeartRateZone: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not a Heart Rate Zone message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .heartRateZone else { return nil }
		self.message = message
	}
}

// MARK: - Fields for the message text

extension AGFitHeartRateZone {

	var name: String? {
		garmin.string(HrZoneMesg.nameFieldNum)
	}

	var messageIndex: UInt16? {
		garmin.integer(HrZoneMesg.messageIndexFieldNum, as: UInt16.self)
	}

	var heartRate: Measurement<UnitCadence>? {
		garmin.measurement(HrZoneMesg.highBpmFieldNum)
	}
}
