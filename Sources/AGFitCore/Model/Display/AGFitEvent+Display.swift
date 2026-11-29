//
//  AGFitEvent+Display.swift
//  AGFitCore
//
//  Moved from EventMessage+SpecificAdditions.swift (created by Antony Gardiner, 27/01/23).
//

import Foundation
import FitnessUnits

extension AGFitEvent: AGFitMessageDisplay {
	var messageName: String {
		"Event"
	}

	var nameValues: [NameValueUnitType] {
		var result: [NameValueUnitType] = []

		if let timestamp = timestamp?.timeIntervalSince1970 {
			result.append(NameValueUnitType(name: "timestamp", value: "\(Int(timestamp))", unit: "s"))
		}
		if let event {
			result.append(NameValueUnitType(name: "event", value: event.name))
		}
		if let eventType {
			result.append(NameValueUnitType(name: "type", value: eventType.name))
		}
		if let eventGroup {
			result.append(NameValueUnitType(name: "group", value: String(eventGroup)))
		}
		if let frontGearNum {
			result.append(NameValueUnitType(name: "FGearNo", value: String(frontGearNum)))
		}
		if let frontGear {
			result.append(NameValueUnitType(name: "FGear", value: String(frontGear)))
		}
		if let rearGearNum {
			result.append(NameValueUnitType(name: "RGearNo", value: String(rearGearNum)))
		}
		if let rearGear {
			result.append(NameValueUnitType(name: "RGear", value: String(rearGear)))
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
