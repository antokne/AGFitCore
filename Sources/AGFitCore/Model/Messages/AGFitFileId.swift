//
//  AGFitFileId.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

/// The typed message for a File ID message (0).
public struct AGFitFileId: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not a File ID message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .fileId else { return nil }
		self.message = message
	}
}

// MARK: - Fields for the message text

extension AGFitFileId {

	var fileCreationDate: Date? {
		garmin.date(FileIdMesg.timeCreatedFieldNum)
	}

	var deviceSerialNumber: UInt32? {
		garmin.integer(FileIdMesg.serialNumberFieldNum, as: UInt32.self)
	}

	var productName: String? {
		garmin.string(FileIdMesg.productNameFieldNum)
	}

	var product: UInt16? {
		garmin.integer(FileIdMesg.productFieldNum, as: UInt16.self)
	}

	var manufacturer: AGFitManufacturer? {
		garmin.manufacturer(FileIdMesg.manufacturerFieldNum)
	}

	var fileNumber: UInt16? {
		garmin.integer(FileIdMesg.numberFieldNum, as: UInt16.self)
	}

	var fileType: AGFitEnumValue? {
		garmin.enumValue(FileIdMesg.typeFieldNum)
	}
}

// MARK: - New recordings

extension AGFitFileId {

	/// Makes a File ID message for a new activity file.
	///
	/// - Parameters:
	///   - productName: The name of the app or device.
	///   - creationDate: The time the file was created.
	///   - manufacturerId: The FIT manufacturer. An unknown value gives the manufacturer "unknown".
	init(productName: String?, creationDate: Date, manufacturerId: Int = 0) {
		let fileId = AGFitGarminMessage.new(.fileId)
		fileId.setDate(FileIdMesg.timeCreatedFieldNum, creationDate)
		// An unknown manufacturer is 0, as before.
		let isKnown = AGFitEnumNames.manufacturer[manufacturerId] != nil
		fileId.setValue(FileIdMesg.manufacturerFieldNum, isKnown ? UInt16(manufacturerId) : 0)
		fileId.setValue(FileIdMesg.typeFieldNum, FITSwiftSDK.File.activity.rawValue)
		fileId.setValue(FileIdMesg.productNameFieldNum, productName)
		self.message = AGFitMessage(fileId)
	}

}
