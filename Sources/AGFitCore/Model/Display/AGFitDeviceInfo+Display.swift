//
//  AGFitDeviceInfo+Display.swift
//  AGFitCore
//
//  Moved from DeviceInfoMessage+SpecificAdditions.swift (created by Antony Gardiner, 27/01/23).
//

import Foundation
import FitnessUnits

extension AGFitDeviceInfo: AGFitMessageDisplay {
	var messageName: String {
		"DeviceInfo"
	}

	var nameValues: [NameValueUnitType] {
		var result: [NameValueUnitType] = []

		if let timestamp = timestamp?.timeIntervalSince1970 {
			result.append(NameValueUnitType(name: "timestamp", value: "\(Int(timestamp))", unit: "s"))
		}
		if let serialNumber {
			result.append(NameValueUnitType(name: "SerialNo", value: String(serialNumber)))
		}
		if let cumulativeOpTime {
			result.append(NameValueUnitType(name: "OperatingTime", value: formatter.formatUnitValue(measurement: cumulativeOpTime)))
		}
		if let product {
			result.append(NameValueUnitType(name: "product", value: String(product)))
		}
		if let productName {
			result.append(NameValueUnitType(name: "productName", value: String(productName)))
		}
		if let manufacturer {
			result.append(NameValueUnitType(name: "manufacturer", value: "\(manufacturer.id):\(manufacturer.name)"))
		}
		if let softwareVersion {
			result.append(NameValueUnitType(name: "sw ver", value: String(softwareVersion)))
		}
		if let batteryStatus = batteryStatus?.name {
			result.append(NameValueUnitType(name: "bat", value: batteryStatus))
		}
		if let batteryVoltage {
			result.append(NameValueUnitType(name: "batV", value: formatter.formatUnitValue(measurement: batteryVoltage)))
		}
		if let deviceNumber {
			result.append(NameValueUnitType(name: "AntdeviceNum", value: String(deviceNumber)))
		}
		if let deviceIndex {
			result.append(NameValueUnitType(name: "deviceIndex", value: String(deviceIndex)))
		}
		if let deviceType {
			result.append(NameValueUnitType(name: "deviceType", value: String(deviceType.name)))
		}
		if let hardwareVersion {
			result.append(NameValueUnitType(name: "hwVer", value: String(hardwareVersion)))
		}
		if let bodylocation {
			result.append(NameValueUnitType(name: "location", value: String(bodylocation.rawValue)))
		}
		if let sensorDescription {
			result.append(NameValueUnitType(name: "descr", value: String(sensorDescription)))
		}
		if let transmissionType {
			result.append(NameValueUnitType(name: "transmissionType", value: String(transmissionType.rawValue)))
		}
		if let antNetwork {
			result.append(NameValueUnitType(name: "antNetwork", value: String(antNetwork.rawValue)))
		}
		if let source {
			result.append(NameValueUnitType(name: "source", value: source.name))
		}
		return result
	}

	func specificMessageIsValid() -> Bool {
		true
	}

	var specificInvalidReason: String {
		let message: String = ""

		return message
	}

}
