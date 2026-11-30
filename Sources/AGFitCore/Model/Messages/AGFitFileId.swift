//
//  AGFitFileId.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits
import AntMessageProtocol

/// The typed message for a File ID message (0).
public struct AGFitFileId: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let fileId: FileIdMessage?

	/// The typed message for `message`, or nil when it is not a File ID message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .fileId else { return nil }
		self.message = message
		self.fileId = message.fitMessage as? FileIdMessage
	}
}

// MARK: - Fields for the message text

extension AGFitFileId {

	var fileCreationDate: Date? {
		fileId?.fileCreationDate?.recordDate ?? garmin?.date(FileIdMesg.timeCreatedFieldNum)
	}

	var deviceSerialNumber: UInt32? {
		fileId?.deviceSerialNumber ?? garmin?.integer(FileIdMesg.serialNumberFieldNum, as: UInt32.self)
	}

	var productName: String? {
		fileId?.productName ?? garmin?.string(FileIdMesg.productNameFieldNum)
	}

	var product: UInt16? {
		fileId?.product ?? garmin?.integer(FileIdMesg.productFieldNum, as: UInt16.self)
	}

	var manufacturer: AGFitManufacturer? {
		fileId?.manufacturer.map { AGFitManufacturer(id: $0.manufacturerID, name: $0.name) } ?? garmin?.manufacturer(FileIdMesg.manufacturerFieldNum)
	}

	var fileNumber: UInt16? {
		fileId?.fileNumber ?? garmin?.integer(FileIdMesg.numberFieldNum, as: UInt16.self)
	}

	var fileType: AGFitEnumValue? {
		fileId?.fileType.map { AGFitEnumValue(rawValue: Int($0.rawValue)) } ?? garmin?.enumValue(FileIdMesg.typeFieldNum)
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
		let manufacturer = Manufacturer.supportedManufacturers.first { $0.manufacturerID == manufacturerId } ?? Manufacturer.unknown
		let fileId = FileIdMessage(fileCreationDate: FitTime(date: creationDate),
								   manufacturer: manufacturer,
								   fileType: .activity,
								   productName: productName)
		self.message = AGFitMessage(fileId)
		self.fileId = fileId
	}
}
