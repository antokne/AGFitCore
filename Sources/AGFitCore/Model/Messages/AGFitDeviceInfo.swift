//
//  AGFitDeviceInfo.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import AntMessageProtocol

/// The typed message for a Device Info message (23).
public struct AGFitDeviceInfo: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let deviceInfo: DeviceInfoMessage?

	/// The typed message for `message`, or nil when it is not a Device Info message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .deviceInfo else { return nil }
		self.message = message
		self.deviceInfo = message.fitMessage as? DeviceInfoMessage
	}

	/// Makes a new Device Info message.
	public init(
		timestamp: Date? = nil,
		productName: String? = nil,
		manufacturer: AGFitManufacturer? = nil,
		batteryStatus: AGFitBatteryStatus? = nil,
		deviceIndex: UInt8? = nil
	) {
		let deviceInfo = DeviceInfoMessage(timeStamp: timestamp.map { FitTime(date: $0) },
										   productName: productName,
										   manufacturer: manufacturer?.manufacturer,
										   batteryStatus: batteryStatus?.batteryStatus,
										   deviceIndex: deviceIndex.map(DeviceIndex.init(index:)))
		self.message = AGFitMessage(deviceInfo)
		self.deviceInfo = deviceInfo
	}
}
