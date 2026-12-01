//
//  AGFitDeviceInfo+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitDeviceInfo {

	var timestamp: Date? {
		garmin.date(DeviceInfoMesg.timestampFieldNum)
	}

	var serialNumber: UInt32? {
		garmin.integer(DeviceInfoMesg.serialNumberFieldNum, as: UInt32.self)
	}

	var cumulativeOpTime: Measurement<UnitDuration>? {
		garmin.measurement(DeviceInfoMesg.cumOperatingTimeFieldNum)
	}

	var product: UInt16? {
		garmin.integer(DeviceInfoMesg.productFieldNum, as: UInt16.self)
	}

	var productName: String? {
		garmin.string(DeviceInfoMesg.productNameFieldNum)
	}

	var manufacturer: AGFitManufacturer? {
		garmin.manufacturer(DeviceInfoMesg.manufacturerFieldNum)
	}

	var softwareVersion: UInt16? {
		garmin.rawInteger(DeviceInfoMesg.softwareVersionFieldNum).flatMap(UInt16.init(exactly:))
	}

	var batteryStatus: AGFitEnumValue? {
		garmin.enumValue(DeviceInfoMesg.batteryStatusFieldNum, name: AGFitGarminNames.batteryStatus)
	}

	var batteryVoltage: Measurement<UnitElectricPotentialDifference>? {
		garmin.measurement(DeviceInfoMesg.batteryVoltageFieldNum)
	}

	var deviceNumber: UInt16? {
		garmin.integer(DeviceInfoMesg.antDeviceNumberFieldNum, as: UInt16.self)
	}

	var deviceIndex: UInt8? {
		garmin.integer(DeviceInfoMesg.deviceIndexFieldNum, as: UInt8.self)
	}

	var deviceType: AGFitEnumValue? {
		garmin.enumValue(DeviceInfoMesg.deviceTypeFieldNum, name: AGFitGarminNames.antplusDeviceType)
	}

	var hardwareVersion: UInt8? {
		garmin.integer(DeviceInfoMesg.hardwareVersionFieldNum, as: UInt8.self)
	}

	var bodylocation: AGFitEnumValue? {
		garmin.enumValue(DeviceInfoMesg.sensorPositionFieldNum)
	}

	var sensorDescription: String? {
		garmin.string(DeviceInfoMesg.descriptorFieldNum)
	}

	var transmissionType: AGFitEnumValue? {
		garmin.enumValue(DeviceInfoMesg.antTransmissionTypeFieldNum)
	}

	var antNetwork: AGFitEnumValue? {
		garmin.enumValue(DeviceInfoMesg.antNetworkFieldNum)
	}

	var source: AGFitEnumValue? {
		garmin.enumValue(DeviceInfoMesg.sourceTypeFieldNum, name: AGFitGarminNames.sourceType)
	}
}

extension AGFitDeviceInfo {

	/// The battery percent from the developer field "charge", if the device wrote it.
	var batteryPercent: Int? {
		AGFitDeviceInfo.batteryPercent(in: garmin.developerValues)
	}
}

extension AGFitDeviceInfo {

	/// The battery charge from the developer field "charge", as in AGFitCore 1.x.
	static func batteryPercent(in developerValues: [AGFitDeveloperValue]) -> Int? {
		for developerValue in developerValues {
			if developerValue.fieldName == "charge", let value = developerValue.value as? Double {
				return Int(value)
			}
		}
		return nil
	}
}
