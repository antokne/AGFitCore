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
	///
	/// - Parameter batteryCharge: The battery percent. The message gets the developer field "charge"
	///   (see `chargeFieldDescription()`). `AGFitDeviceViewModel` uses it for the battery usage and estimate.
	public init(
		timestamp: Date? = nil,
		productName: String? = nil,
		manufacturer: AGFitManufacturer? = nil,
		batteryStatus: AGFitBatteryStatus? = nil,
		deviceIndex: UInt8? = nil,
		batteryCharge: UInt8? = nil
	) {
		let deviceInfo = AGFitGarminMessage.new(.deviceInfo)
		deviceInfo.setDate(DeviceInfoMesg.timestampFieldNum, timestamp)
		deviceInfo.setValue(DeviceInfoMesg.productNameFieldNum, productName)
		deviceInfo.setValue(DeviceInfoMesg.manufacturerFieldNum, manufacturer?.id)
		deviceInfo.setValue(DeviceInfoMesg.batteryStatusFieldNum, batteryStatus?.rawValue)
		deviceInfo.setValue(DeviceInfoMesg.deviceIndexFieldNum, deviceIndex)
		self.message = AGFitMessage(deviceInfo)
		if let batteryCharge {
			message.addDeveloperData(batteryCharge, field: Self.chargeFieldDescription())
		}
	}

	/// The developer field "charge" (the battery percent), as Wahoo devices write it:
	/// developer data index 1, field number 0, `uint8`, units "%".
	///
	/// A file that has a Device Info message with this field must also have this field description,
	/// and a Developer Data ID message with the developer data index 1.
	static func chargeFieldDescription() -> AGFitFieldDescription {
		AGFitFieldDescription(name: "charge", developerDataIndex: 1, fieldDefinitionNumber: 0, units: "%", baseType: .uint8)
	}
}
