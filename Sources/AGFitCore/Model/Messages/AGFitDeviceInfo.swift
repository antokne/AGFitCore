//
//  AGFitDeviceInfo.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK

/// The typed message for a Device Info message (23).
public struct AGFitDeviceInfo: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not a Device Info message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .deviceInfo else { return nil }
		self.message = message
	}

	/// Makes a new Device Info message.
	public init(
		timestamp: Date? = nil,
		productName: String? = nil,
		manufacturer: AGFitManufacturer? = nil,
		batteryStatus: AGFitBatteryStatus? = nil,
		deviceIndex: UInt8? = nil
	) {
		let deviceInfo = AGFitGarminMessage.new(.deviceInfo)
		deviceInfo.setDate(DeviceInfoMesg.timestampFieldNum, timestamp)
		deviceInfo.setValue(DeviceInfoMesg.productNameFieldNum, productName)
		deviceInfo.setValue(DeviceInfoMesg.manufacturerFieldNum, manufacturer?.id)
		deviceInfo.setValue(DeviceInfoMesg.batteryStatusFieldNum, batteryStatus?.rawValue)
		deviceInfo.setValue(DeviceInfoMesg.deviceIndexFieldNum, deviceIndex)
		self.message = AGFitMessage(deviceInfo)
	}

}
