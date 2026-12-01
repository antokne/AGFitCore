//
//  AGFitWriter.swift
//  Gruppo
//
//  Created by Antony Gardiner on 17/05/23.
//

import Foundation
import AGCore
import FITSwiftSDK

public enum AGFitWriterError: Error {
	case NoFileIdMessage
	case FailedToWriteFile(error: Error)
}

/// Writes FIT files with the Garmin FIT Swift SDK encoder.
///
/// Add the messages with the `append` functions and then call `write()`, or write a complete list of decoded
/// messages with `write(messages:fieldDescriptions:)`.
public class AGFitWriter {

	/// file location to write to
	private var fileURL: URL

	private(set) var messages: [AGFitMessage] = []
	private(set) var fieldDescriptions: [AGFitFieldDescription] = []

	let logger = AGLogger(subsystem: "com.antokne.fitcore", category: "AGFitWriter")

	public init(fileURL: URL) {
		self.fileURL = fileURL
	}

	/// Adds a message to the list of messages to write.
	func append(_ message: AGFitMessage) {
		messages.append(message)
	}

	/// Adds a developer data ID message.
	func append(_ developerDataId: AGFitDeveloperDataId) {
		messages.append(developerDataId.message)
	}

	/// Adds a developer field description.
	func append(_ fieldDescription: AGFitFieldDescription) {
		fieldDescriptions.append(fieldDescription)
	}

	/// Writes a complete list of decoded messages to the file, with the developer field descriptions.
	///
	/// Use this function to save a file that `AGFitReader` read, after you change some messages.
	/// The function keeps the order of `messages`, with these exceptions:
	/// - The encoder writes the File ID message first.
	/// - The encoder writes all developer data ID messages and all `fieldDescriptions` after the File ID message.
	///
	/// - Parameters:
	///   - messages: All messages, in file order. This list can include the File ID and developer data ID messages.
	///   - fieldDescriptions: The developer field descriptions, for example `AGFitReader.fieldDescriptions`.
	/// - Returns: nil, or the error.
	func write(messages: [AGFitMessage], fieldDescriptions: [AGFitFieldDescription]) -> AGFitWriterError? {
		write(messages: messages, fieldDescriptions: fieldDescriptions, includesDeveloperFields: true)
	}

	/// Writes the messages to the file without developer field descriptions and developer fields.
	///
	/// The function writes the messages in their order, after the File ID message. It does not move the developer data ID messages.
	/// To keep the developer fields, use `AGRawFitViewModel.write(to:)`.
	///
	/// - Parameter messages: All messages, in file order, with the File ID message.
	/// - Returns: nil, or the error.
	public func writeWithoutDeveloperFields(messages: [AGFitMessage]) -> AGFitWriterError? {
		write(messages: messages, fieldDescriptions: [], includesDeveloperFields: false)
	}

	/// Writes the messages that the `append` functions added.
	func write() -> AGFitWriterError? {
		write(messages: messages, fieldDescriptions: fieldDescriptions, includesDeveloperFields: true)
	}

	/// Writes the messages with the Garmin encoder, in one pass.
	///
	/// The order is: the File ID message, then the developer data ID messages and the field descriptions,
	/// then the other messages in their order. A Lap without a timestamp is not written.
	/// Each message has only its stored fields: the expanded component fields are not written.
	/// The encoder writes all messages in little-endian byte order.
	private func write(messages: [AGFitMessage],
					   fieldDescriptions: [AGFitFieldDescription],
					   includesDeveloperFields: Bool) -> AGFitWriterError? {
		let garminMessages = messages.map(\.garminMessage)
		guard let fileId = garminMessages.first(where: { $0.globalNumber == MesgNum.fileId.rawValue }) else {
			return .NoFileIdMessage
		}

		logger.info("Start write")
		let encoder = FITSwiftSDK.Encoder()
		encoder.write(mesg: fileId.encodedMesg(includesDeveloperFields: includesDeveloperFields))

		if includesDeveloperFields {
			for message in garminMessages where message.globalNumber == MesgNum.developerDataId.rawValue {
				encoder.write(mesg: message.encodedMesg())
			}
			for description in fieldDescriptions {
				encoder.write(mesg: description.garminMessage)
			}
		}

		for message in garminMessages {
			switch message.globalNumber {
			case MesgNum.fileId.rawValue, MesgNum.fieldDescription.rawValue:
				continue
			case MesgNum.developerDataId.rawValue where includesDeveloperFields:
				continue
			case MesgNum.lap.rawValue where message.double(LapMesg.timestampFieldNum) == nil:
				logger.warning("Got a nil lap message time stamp!!!")
				continue
			default:
				encoder.write(mesg: message.encodedMesg(includesDeveloperFields: includesDeveloperFields))
			}
		}

		do {
			try encoder.close().write(to: fileURL)
		} catch {
			logger.fault("failed to save to file \(error)")
			return AGFitWriterError.FailedToWriteFile(error: error)
		}
		logger.info("write completed")
		return nil
	}
}
