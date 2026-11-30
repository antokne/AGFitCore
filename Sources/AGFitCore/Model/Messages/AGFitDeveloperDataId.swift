//
//  AGFitDeveloperDataId.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Developer Data ID message (207).
public struct AGFitDeveloperDataId: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let developerDataId: DeveloperDataIdMessage?

	/// The typed message for `message`, or nil when it is not a Developer Data ID message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .developerDataId else { return nil }
		self.message = message
		self.developerDataId = message.fitMessage as? DeveloperDataIdMessage
	}
}

// MARK: - Fields for the message text

extension AGFitDeveloperDataId {

	var developerId: Data? {
		developerDataId?.developerId ?? garmin?.bytes(DeveloperDataIdMesg.developerIdFieldNum)
	}

	var applicationId: Data? {
		developerDataId?.applicationId ?? garmin?.bytes(DeveloperDataIdMesg.applicationIdFieldNum)
	}

	var applicationVersion: UInt32? {
		developerDataId?.applicationVersion ?? garmin?.integer(DeveloperDataIdMesg.applicationVersionFieldNum, as: UInt32.self)
	}

	var manufacturer: AGFitManufacturer? {
		developerDataId?.manufacturer.map { AGFitManufacturer(id: $0.manufacturerID, name: $0.name) } ?? garmin?.manufacturer(DeveloperDataIdMesg.manufacturerIdFieldNum)
	}

	var dataIndex: UInt8? {
		developerDataId?.dataIndex ?? garmin?.integer(DeveloperDataIdMesg.developerDataIndexFieldNum, as: UInt8.self)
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
