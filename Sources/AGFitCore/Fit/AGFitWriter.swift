//
//  AGFitWriter.swift
//  Gruppo
//
//  Created by Antony Gardiner on 17/05/23.
//

import Foundation
import AGCore
import FitDataProtocol
import FITSwiftSDK

public enum AGFitWriterError: Error {
	case NoFileIdMessage
	case FailedToWriteFile(error: Error)
	/// The messages came from two backends. One file must have messages from one backend.
	case MixedBackends
}


/*
  Accecpts fit messages and then writes to file in one go when requested.
 
 */

public class AGFitWriter {

	/// file location to write to
	private var fileURL: URL
	
	private(set) var messages: [FitMessage] = []
	
	private(set) var developerDataIDs: [DeveloperDataIdMessage] = []
	private(set) var fieldDescriptions: [FieldDescriptionMessage] = []
	
	let logger = AGLogger(subsystem: "com.antokne.fitcore", category: "AGFitWriter")

	public init(fileURL: URL) {
		self.fileURL = fileURL
	}

	func appendDeveloperDataId(developerDataID: DeveloperDataIdMessage) {
		developerDataIDs.append(developerDataID)
	}
	
	func appendFieldDescription(fieldDescription: FieldDescriptionMessage) {
		fieldDescriptions.append(fieldDescription)
	}
	
	func appendMessage(message: FitMessage) {
		// appends to the list of messages to write to a file
		
		guard message as? DeveloperDataIdMessage == nil else {
			assert(false, "Use add appendDeveloperDataId method")
			return
		}
		guard message as? FieldDescriptionMessage == nil else {
			assert(false, "Use add appendFieldDescription method")
			return
		}

		
		messages.append(message)
	}

	/// Adds a message to the list of messages to write. Use the other append functions for developer data.
	///
	/// A Garmin message is not added. Its backend is read-only.
	func append(_ message: AGFitMessage) {
		guard let fitMessage = message.fitMessage else {
			assertionFailure("Use write(messages:fieldDescriptions:) for Garmin messages")
			return
		}
		appendMessage(message: fitMessage)
	}

	/// Adds a developer data ID message.
	func append(_ developerDataId: AGFitDeveloperDataId) {
		guard let message = developerDataId.developerDataId else {
			assertionFailure("Use write(messages:fieldDescriptions:) for Garmin messages")
			return
		}
		appendDeveloperDataId(developerDataID: message)
	}

	/// Adds a developer field description.
	func append(_ fieldDescription: AGFitFieldDescription) {
		guard let description = fieldDescription.fieldDescription else {
			assertionFailure("Use write(messages:fieldDescriptions:) for Garmin messages")
			return
		}
		appendFieldDescription(fieldDescription: description)
	}

	func appendMessages(messages: [FitMessage]) {
		// appends to the list of messages to write to a file
		self.messages.append(contentsOf: messages)
	}
	
	/// Writes a complete list of decoded messages to the file.
	///
	/// Use this function to save a file that `AGFitReader` read, after you change some messages.
	/// The function keeps the order of `messages`, with these exceptions:
	/// - The FIT encoder writes the file ID message first.
	/// - The FIT encoder writes all developer data ID messages and all `fieldDescriptions` after the file ID message.
	///
	/// - Parameters:
	///   - messages: All messages, in file order. This list can include the file ID and developer data ID messages.
	///   - fieldDescriptions: The developer field descriptions, for example `AGFitReader.fieldDescriptions`.
	/// - Returns: nil, or the error.
	func write(messages: [FitMessage], fieldDescriptions: [FieldDescriptionMessage]) -> AGFitWriterError? {
		self.messages = []
		self.developerDataIDs = []
		self.fieldDescriptions = fieldDescriptions

		for message in messages {
			switch message {
			case let developerDataID as DeveloperDataIdMessage:
				appendDeveloperDataId(developerDataID: developerDataID)
			case let fieldDescription as FieldDescriptionMessage:
				// Field descriptions come from the fieldDescriptions parameter. Do not write them twice.
				if self.fieldDescriptions.contains(where: { $0 === fieldDescription }) == false {
					appendFieldDescription(fieldDescription: fieldDescription)
				}
			default:
				self.messages.append(message)
			}
		}

		return write()
	}

	/// Writes a complete list of messages to the file, with the developer field descriptions.
	///
	/// See `write(messages:fieldDescriptions:)` for the order rules.
	///
	/// Fork messages use the fork encoder, and Garmin messages use the Garmin encoder.
	func write(messages: [AGFitMessage], fieldDescriptions: [AGFitFieldDescription]) -> AGFitWriterError? {
		switch Self.backend(of: messages) {
		case nil:
			return .MixedBackends
		case .garmin:
			return writeWithGarmin(messages: messages, fieldDescriptions: fieldDescriptions, includesDeveloperFields: true)
		case .fitDataProtocol:
			break
		}
		return write(messages: messages.fitMessages, fieldDescriptions: fieldDescriptions.compactMap(\.fieldDescription))
	}

	/// Writes the messages to the file without developer field descriptions.
	///
	/// The function writes the messages in their order, after the file ID message. It does not move the developer data ID messages.
	/// The file has no field descriptions, so a FIT reader cannot decode the developer fields.
	/// To keep the developer fields, use `AGRawFitViewModel.write(to:)`.
	///
	/// - Parameter messages: All messages, in file order, with the file ID message.
	/// - Returns: nil, or the error.
	public func writeWithoutDeveloperFields(messages: [AGFitMessage]) -> AGFitWriterError? {
		switch Self.backend(of: messages) {
		case nil:
			return .MixedBackends
		case .garmin:
			return writeWithGarmin(messages: messages, fieldDescriptions: [], includesDeveloperFields: false)
		case .fitDataProtocol:
			break
		}
		self.messages = messages.fitMessages
		self.developerDataIDs = []
		self.fieldDescriptions = []
		return write()
	}

	func write() -> AGFitWriterError? {
		
		logger.info("Start write")
		let encoder = FitFileEncoder(dataValidityStrategy: .none)
		
		var writeMessages: [FitMessage] = []
		
		var fileIdIdMessage: FileIdMessage? = nil
		for message in messages {
			
			switch message {
			case let fielIdMsg as FileIdMessage:
				fileIdIdMessage = fielIdMsg
			case let lapMsg as LapMessage:
				if lapMsg.timeStamp?.recordDate != nil {
					writeMessages.append(message)
				}
				else {
					logger.warning("Got a nil lap message time stamp!!!")
				}
				
			default:
				writeMessages.append(message)
				break;
			}
		}
		
		guard let fileIdIdMessage else {
			return AGFitWriterError.NoFileIdMessage
		}
		
		let result = encoder.encode(fileIdMessage: fileIdIdMessage,
									messages: writeMessages,
									developerDataIDs: developerDataIDs,
									fieldDescriptions: fieldDescriptions)
		switch result {
		case .success(let data):
			do {
				try data.write(to: fileURL)
			}
			catch {
				logger.fault("failed to save to file \(error)")
				return AGFitWriterError.FailedToWriteFile(error: error)
			}
		case .failure(let error):
			logger.fault("dam encoding failed \(error)")
			return AGFitWriterError.FailedToWriteFile(error: error)
		}
		
		logger.info("write completed")

		return nil
		
	}

	// MARK: - Garmin

	/// The backend of all messages, or nil when the messages come from two backends. The fork for no messages.
	private static func backend(of messages: [AGFitMessage]) -> AGFitBackend? {
		let backends = Set(messages.map(\.backend))
		guard backends.count <= 1 else { return nil }
		return backends.first ?? .fitDataProtocol
	}

	/// Writes Garmin messages with the Garmin encoder, in one pass.
	///
	/// The order rule is the same as the fork: the File ID message, then the developer data ID messages and the
	/// field descriptions, then the other messages in their order. A Lap without a timestamp is not written.
	/// Each message has only its stored fields: the expanded component fields are not written.
	/// The encoder writes all messages in little-endian byte order.
	private func writeWithGarmin(messages: [AGFitMessage],
								 fieldDescriptions: [AGFitFieldDescription],
								 includesDeveloperFields: Bool) -> AGFitWriterError? {
		let garminMessages = messages.compactMap(\.garminMessage)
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
				if let mesg = description.garminMessage {
					encoder.write(mesg: mesg)
				}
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
