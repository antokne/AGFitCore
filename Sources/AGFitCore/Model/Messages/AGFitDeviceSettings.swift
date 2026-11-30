//
//  AGFitDeviceSettings.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Device Settings message (2).
public struct AGFitDeviceSettings: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let deviceSettings: DeviceSettingsMessage?

	/// The typed message for `message`, or nil when it is not a Device Settings message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .deviceSettings else { return nil }
		self.message = message
		self.deviceSettings = message.fitMessage as? DeviceSettingsMessage
	}
}

// MARK: - Fields for the message text

extension AGFitDeviceSettings {

	var clockTime: Date? {
		deviceSettings?.clockTime?.recordDate ?? garmin?.date(DeviceSettingsMesg.clockTimeFieldNum)
	}
}
