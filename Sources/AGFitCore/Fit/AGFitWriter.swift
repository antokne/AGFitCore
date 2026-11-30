//
//  AGFitWriter.swift
//  Gruppo
//
//  Created by Antony Gardiner on 17/05/23.
//

import Foundation
import AGCore
import FitDataProtocol

public enum AGFitWriterError: Error {
	case NoFileIdMessage
	case FailedToWriteFile(error: Error)
	/// A message came from the Garmin backend. The Garmin backend is read-only until Phase 4 of the migration plan.
	case ReadOnlyBackend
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
			assertionFailure("The Garmin backend is read-only")
			return
		}
		appendMessage(message: fitMessage)
	}

	/// Adds a developer data ID message.
	func append(_ developerDataId: AGFitDeveloperDataId) {
		guard let message = developerDataId.developerDataId else {
			assertionFailure("The Garmin backend is read-only")
			return
		}
		appendDeveloperDataId(developerDataID: message)
	}

	/// Adds a developer field description.
	func append(_ fieldDescription: AGFitFieldDescription) {
		appendFieldDescription(fieldDescription: fieldDescription.fieldDescription)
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
	func write(messages: [AGFitMessage], fieldDescriptions: [AGFitFieldDescription]) -> AGFitWriterError? {
		guard messages.allSatisfy(\.backend.supportsEditing) else {
			return .ReadOnlyBackend
		}
		return write(messages: messages.fitMessages, fieldDescriptions: fieldDescriptions.map(\.fieldDescription))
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
		guard messages.allSatisfy(\.backend.supportsEditing) else {
			return .ReadOnlyBackend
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
	
	
}
