//
//  AGFitFileId+Display.swift
//  AGFitCore
//
//  Moved from FileIdMessage+SpecificAdditions.swift (created by Antony Gardiner, 27/01/23).
//

import Foundation
import FitnessUnits

extension AGFitFileId: AGFitMessageDisplay {

	var messageName: String {
		"FileId"
	}

	var nameValues: [NameValueUnitType] {
		var result: [NameValueUnitType] = []

		if let timestamp = fileCreationDate?.timeIntervalSince1970 {
			result.append(NameValueUnitType(name: "CreateTime", value: String(timestamp)))
		}
		if let serialNo = deviceSerialNumber {
			result.append(NameValueUnitType(name: "SerialNo", value: "\(Int(serialNo))"))
		}
		if let productName {
			result.append(NameValueUnitType(name: "productName", value: productName))
		}
		if let product {
			result.append(NameValueUnitType(name: "productName", value: String(product)))
		}
		if let manufacturer = manufacturer {
			result.append(NameValueUnitType(name: "manufacturer", value: "\(Int(manufacturer.id)) \(manufacturer.name)"))
		}
		if let fileNumber {
			result.append(NameValueUnitType(name: "fileNumber", value: String(fileNumber)))
		}
		if let fileType = fileType?.rawValue {
			result.append(NameValueUnitType(name: "fileType", value: String(fileType)))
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
