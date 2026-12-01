//
//  AGFitDeveloperDataId.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Developer Data ID message (207).
public struct AGFitDeveloperDataId: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not a Developer Data ID message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .developerDataId else { return nil }
		self.message = message
	}
}

// MARK: - Fields for the message text

extension AGFitDeveloperDataId {

	var developerId: Data? {
		garmin.bytes(DeveloperDataIdMesg.developerIdFieldNum)
	}

	var applicationId: Data? {
		garmin.bytes(DeveloperDataIdMesg.applicationIdFieldNum)
	}

	var applicationVersion: UInt32? {
		garmin.integer(DeveloperDataIdMesg.applicationVersionFieldNum, as: UInt32.self)
	}

	var manufacturer: AGFitManufacturer? {
		garmin.manufacturer(DeveloperDataIdMesg.manufacturerIdFieldNum)
	}

	var dataIndex: UInt8? {
		garmin.integer(DeveloperDataIdMesg.developerDataIndexFieldNum, as: UInt8.self)
	}
}

// MARK: - New recordings

extension AGFitDeveloperDataId {

	/// Makes a Developer Data ID message with only the developer data index.
	init(dataIndex: UInt8) {
		let developerDataId = AGFitGarminMessage.new(.developerDataId)
		developerDataId.setValue(DeveloperDataIdMesg.developerDataIndexFieldNum, dataIndex)
		self.message = AGFitMessage(developerDataId)
	}

}
