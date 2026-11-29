//
//  AGFitDeviceSettings.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

/// The typed message for a Device Settings message (2).
public struct AGFitDeviceSettings {
	public let message: AGFitMessage
	let deviceSettings: DeviceSettingsMessage

	/// The typed message for `message`, or nil when it is not a Device Settings message.
	public init?(_ message: AGFitMessage) {
		guard let deviceSettings = message.fitMessage as? DeviceSettingsMessage else { return nil }
		self.message = message
		self.deviceSettings = deviceSettings
	}
}

// MARK: - Fields for the message text

extension AGFitDeviceSettings {

	var clockTime: Date? {
		deviceSettings.clockTime?.recordDate
	}
}
