//
//  AGFitDeviceSettings+Display.swift
//  AGFitCore
//
//  Moved from DeviceSettingsMessage+SpecificAdditions.swift (created by Antony Gardiner, 27/01/23).
//

import Foundation
import FitnessUnits

extension AGFitDeviceSettings: AGFitMessageDisplay {

	var messageName: String {
		"DeviceSetting"
	}

	var nameValues: [NameValueUnitType] {
		var result: [NameValueUnitType] = []

//		if let activeTimeZone {
//			result.append(NameValueUnitType(name: "activeTimeZone", value: "\(Int(activeTimeZone))"))
//		}
//		if let utcOffset {
//			result.append(NameValueUnitType(name: "utcOffset", value: "\(utcOffset)"))
//		}
		if let date = clockTime {
			result.append(NameValueUnitType(name: "clockTime", value: "\(date)"))
		}
		return result
	}

	func specificMessageIsValid() -> Bool {
		return true
	}

	var specificInvalidReason: String {

		let message: String = ""
		return message
	}

}
