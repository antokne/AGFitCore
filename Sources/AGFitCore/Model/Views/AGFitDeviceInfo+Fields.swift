//
//  AGFitDeviceInfo+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitDeviceInfo {

	var timestamp: Date? {
		deviceInfo.timeStamp?.recordDate
	}

	var serialNumber: UInt32? {
		deviceInfo.serialNumber
	}

	var cumulativeOpTime: Measurement<UnitDuration>? {
		deviceInfo.cumulativeOpTime
	}

	var product: UInt16? {
		deviceInfo.product
	}

	var productName: String? {
		deviceInfo.productName
	}

	var manufacturer: AGFitManufacturer? {
		deviceInfo.manufacturer.map { AGFitManufacturer(id: $0.manufacturerID, name: $0.name) }
	}

	var softwareVersion: UInt16? {
		deviceInfo.softwareVersion
	}

	var batteryStatus: AGFitEnumValue? {
		deviceInfo.batteryStatus.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}

	var batteryVoltage: Measurement<UnitElectricPotentialDifference>? {
		deviceInfo.batteryVoltage
	}

	var deviceNumber: UInt16? {
		deviceInfo.deviceNumber
	}

	var deviceIndex: UInt8? {
		deviceInfo.deviceIndex?.index
	}

	var deviceType: AGFitEnumValue? {
		deviceInfo.deviceType.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}

	var hardwareVersion: UInt8? {
		deviceInfo.hardwareVersion
	}

	var bodylocation: AGFitEnumValue? {
		deviceInfo.bodylocation.map { AGFitEnumValue(rawValue: Int($0.rawValue)) }
	}

	var sensorDescription: String? {
		deviceInfo.sensorDescription
	}

	var transmissionType: AGFitEnumValue? {
		deviceInfo.transmissionType.map { AGFitEnumValue(rawValue: Int($0.rawValue)) }
	}

	var antNetwork: AGFitEnumValue? {
		deviceInfo.antNetwork.map { AGFitEnumValue(rawValue: Int($0.rawValue)) }
	}

	var source: AGFitEnumValue? {
		deviceInfo.source.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}
}

extension AGFitDeviceInfo {

	/// The battery percent from the developer field "charge", if the device wrote it.
	var batteryPercent: Int? {
		deviceInfo.batteryPercent
	}
}
