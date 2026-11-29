//
//  AGFitDeveloperDataId.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

/// The typed message for a Developer Data ID message (207).
public struct AGFitDeveloperDataId {
	public let message: AGFitMessage
	let developerDataId: DeveloperDataIdMessage

	/// The typed message for `message`, or nil when it is not a Developer Data ID message.
	public init?(_ message: AGFitMessage) {
		guard let developerDataId = message.fitMessage as? DeveloperDataIdMessage else { return nil }
		self.message = message
		self.developerDataId = developerDataId
	}
}

// MARK: - Fields for the message text

extension AGFitDeveloperDataId {

	var developerId: Data? {
		developerDataId.developerId
	}

	var applicationId: Data? {
		developerDataId.applicationId
	}

	var applicationVersion: UInt32? {
		developerDataId.applicationVersion
	}

	var manufacturer: AGFitManufacturer? {
		developerDataId.manufacturer.map { AGFitManufacturer(id: $0.manufacturerID, name: $0.name) }
	}

	var dataIndex: UInt8? {
		developerDataId.dataIndex
	}
}

// MARK: - New recordings

extension AGFitDeveloperDataId {

	/// Makes a Developer Data ID message with only the developer data index.
	init(dataIndex: UInt8) {
		let developerDataId = DeveloperDataIdMessage(dataIndex: dataIndex)
		self.message = AGFitMessage(developerDataId)
		self.developerDataId = developerDataId
	}
}
