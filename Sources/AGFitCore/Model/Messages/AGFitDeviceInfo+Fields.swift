//
//  AGFitDeviceInfo+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitDeviceInfo {

	var timestamp: Date? {
		deviceInfo?.timeStamp?.recordDate ?? garmin?.date(DeviceInfoMesg.timestampFieldNum)
	}

	var serialNumber: UInt32? {
		deviceInfo?.serialNumber ?? garmin?.integer(DeviceInfoMesg.serialNumberFieldNum, as: UInt32.self)
	}

	var cumulativeOpTime: Measurement<UnitDuration>? {
		deviceInfo?.cumulativeOpTime ?? garmin?.measurement(DeviceInfoMesg.cumOperatingTimeFieldNum)
	}

	var product: UInt16? {
		deviceInfo?.product ?? garmin?.integer(DeviceInfoMesg.productFieldNum, as: UInt16.self)
	}

	var productName: String? {
		deviceInfo?.productName ?? garmin?.string(DeviceInfoMesg.productNameFieldNum)
	}

	var manufacturer: AGFitManufacturer? {
		deviceInfo?.manufacturer.map { AGFitManufacturer(id: $0.manufacturerID, name: $0.name) } ?? garmin?.manufacturer(DeviceInfoMesg.manufacturerFieldNum)
	}

	var softwareVersion: UInt16? {
		deviceInfo?.softwareVersion ?? garmin?.rawInteger(DeviceInfoMesg.softwareVersionFieldNum).flatMap(UInt16.init(exactly:))
	}

	var batteryStatus: AGFitEnumValue? {
		deviceInfo?.batteryStatus.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(DeviceInfoMesg.batteryStatusFieldNum, name: AGFitGarminNames.batteryStatus)
	}

	var batteryVoltage: Measurement<UnitElectricPotentialDifference>? {
		deviceInfo?.batteryVoltage ?? garmin?.measurement(DeviceInfoMesg.batteryVoltageFieldNum)
	}

	var deviceNumber: UInt16? {
		deviceInfo?.deviceNumber ?? garmin?.integer(DeviceInfoMesg.antDeviceNumberFieldNum, as: UInt16.self)
	}

	var deviceIndex: UInt8? {
		deviceInfo?.deviceIndex?.index ?? garmin?.integer(DeviceInfoMesg.deviceIndexFieldNum, as: UInt8.self)
	}

	var deviceType: AGFitEnumValue? {
		deviceInfo?.deviceType.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(DeviceInfoMesg.deviceTypeFieldNum, name: AGFitGarminNames.antplusDeviceType)
	}

	var hardwareVersion: UInt8? {
		deviceInfo?.hardwareVersion ?? garmin?.integer(DeviceInfoMesg.hardwareVersionFieldNum, as: UInt8.self)
	}

	var bodylocation: AGFitEnumValue? {
		deviceInfo?.bodylocation.map { AGFitEnumValue(rawValue: Int($0.rawValue)) } ?? garmin?.enumValue(DeviceInfoMesg.sensorPositionFieldNum)
	}

	var sensorDescription: String? {
		deviceInfo?.sensorDescription ?? garmin?.string(DeviceInfoMesg.descriptorFieldNum)
	}

	var transmissionType: AGFitEnumValue? {
		deviceInfo?.transmissionType.map { AGFitEnumValue(rawValue: Int($0.rawValue)) } ?? garmin?.enumValue(DeviceInfoMesg.antTransmissionTypeFieldNum)
	}

	var antNetwork: AGFitEnumValue? {
		deviceInfo?.antNetwork.map { AGFitEnumValue(rawValue: Int($0.rawValue)) } ?? garmin?.enumValue(DeviceInfoMesg.antNetworkFieldNum)
	}

	var source: AGFitEnumValue? {
		deviceInfo?.source.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(DeviceInfoMesg.sourceTypeFieldNum, name: AGFitGarminNames.sourceType)
	}
}

extension AGFitDeviceInfo {

	/// The battery percent from the developer field "charge", if the device wrote it.
	var batteryPercent: Int? {
		deviceInfo?.batteryPercent ?? garmin.flatMap { AGFitDeviceInfo.batteryPercent(in: $0.developerValues) }
	}
}

extension AGFitDeviceInfo {

	/// The battery charge from the developer field "charge", as the fork gives it.
	static func batteryPercent(in developerValues: [AGFitDeveloperValue]) -> Int? {
		for developerValue in developerValues {
			if developerValue.fieldName == "charge", let value = developerValue.value as? Double {
				return Int(value)
			}
		}
		return nil
	}
}
