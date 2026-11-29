//
//  AGFitFileId.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

/// A typed view of a File ID message (0).
public struct AGFitFileId {
	public let message: AGFitMessage
	let fileId: FileIdMessage

	/// The typed view of `message`, or nil when it is not a File ID message.
	public init?(_ message: AGFitMessage) {
		guard let fileId = message.fitMessage as? FileIdMessage else { return nil }
		self.message = message
		self.fileId = fileId
	}
}

// MARK: - Fields for the message text

extension AGFitFileId {

	var fileCreationDate: Date? {
		fileId.fileCreationDate?.recordDate
	}

	var deviceSerialNumber: UInt32? {
		fileId.deviceSerialNumber
	}

	var productName: String? {
		fileId.productName
	}

	var product: UInt16? {
		fileId.product
	}

	var manufacturer: AGFitManufacturer? {
		fileId.manufacturer.map { AGFitManufacturer(id: $0.manufacturerID, name: $0.name) }
	}

	var fileNumber: UInt16? {
		fileId.fileNumber
	}

	var fileType: AGFitEnumValue? {
		fileId.fileType.map { AGFitEnumValue(rawValue: Int($0.rawValue)) }
	}
}
