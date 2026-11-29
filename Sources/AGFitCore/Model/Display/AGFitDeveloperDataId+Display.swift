//
//  AGFitDeveloperDataId+Display.swift
//  AGFitCore
//
//  Moved from DeveloperDataIdMessage+SpecificAdditions.swift (created by Antony Gardiner, 27/01/23).
//

import Foundation
import FitnessUnits

extension AGFitDeveloperDataId: AGFitMessageDisplay {
	var messageName: String {
		"DeveloperDataId"
	}

	var nameValues: [NameValueUnitType] {
		var result: [NameValueUnitType] = []

		if let developerId {
			result.append(NameValueUnitType(name: "devId", value: developerId.base64EncodedString()))
		}
		if let applicationId {
			result.append(NameValueUnitType(name: "appId", value: applicationId.base64EncodedString()))
		}
		if let applicationVersion {
			result.append(NameValueUnitType(name: "appVer", value: String(applicationVersion)))
		}
		if let manufacturer {
			result.append(NameValueUnitType(name: "manufacturer", value: "\(manufacturer.id):\(manufacturer.name)"))
		}
		if let dataIndex {
			result.append(NameValueUnitType(name: "dataIndex", value: "\(dataIndex)"))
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
