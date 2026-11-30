//
//  AGFitReader.swift
//  FitViewer
//
//  Created by Antony Gardiner on 6/09/18.
//  Copyright © 2018 Antokne. All rights reserved.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import AGCore

public protocol AGFitReaderProtocol {
	func receivedMessage(message: AGFitMessage)
}

public class AGFitReader {
	
	private(set) public var url: URL
	
	private var messageDelegate: AGFitReaderProtocol?
	
	let logger = AGLogger(subsystem: "com.antokne.fitcore", category: "AGFitReader")

	/// All decoded messages, in the order of the file.
	///
	/// This list does not include field description messages. See `fieldDescriptions`.
	private(set) public var messages: [AGFitMessage] = []

	/// The fork messages that back `messages`.
	var fitMessages: [FitMessage] {
		messages.fitMessages
	}

	/// The `FitDataProtocol` messages that back `messages`, in the same order.
	///
	/// AGFitnessData and AGFitnessCore use this list. They must change to `messages` and the typed messages
	/// before the migration removes `FitDataProtocol` (migration plan, Phase 5).
	@available(*, deprecated, message: "Use messages and the AGFitCore typed messages. FitDataProtocol will be removed.")
	public var fitDataProtocolMessages: [FitMessage] {
		fitMessages
	}

	/// The developer field descriptions of the file.
	///
	/// The decoder does not put these messages in `messages`. An `AGFitWriter` needs them to write developer data.
	private(set) var fieldDescriptions: [FieldDescriptionMessage] = []

	/// The developer field descriptions that the Garmin backend decoded. Empty for the fork backend.
	private(set) var garminFieldDescriptions: [Mesg] = []

	/// The developer field descriptions of the file, from the backend that read it.
	var descriptions: [AGFitFieldDescription] {
		backend == .garmin ? garminFieldDescriptions.map(AGFitFieldDescription.init(garminMessage:))
			: fieldDescriptions.map(AGFitFieldDescription.init)
	}

	/// The developer data ID messages of the file. These are also in `messages`.
	var developerDataIDs: [DeveloperDataIdMessage] {
		fitMessages.compactMap { $0 as? DeveloperDataIdMessage }
	}

	/// The library that decodes the file.
	public let backend: AGFitBackend

	private let keepsUnknownMessages: Bool
	private var fitDecoder: FitFileDecoder

	/// Makes a reader.
	/// - Parameters:
	///   - fileUrl: The FIT file to read.
	///   - messageDelegate: Gets each message while the reader decodes the file.
	///   - keepsUnknownMessages: When true, the reader keeps messages that have no decoder as `UnknownMessage`.
	///     Use true when you must write the file again with all its data. Defaults to false.
	///   - backend: The library that decodes the file. Defaults to `AGFitBackend.defaultBackend`.
	///     The messages of the Garmin backend are read-only: they cannot be converted or saved yet.
	public init(fileUrl: URL,
				messageDelegate: AGFitReaderProtocol? = nil,
				keepsUnknownMessages: Bool = false,
				backend: AGFitBackend = AGFitBackend.defaultBackend) {
		self.url = fileUrl
		self.messageDelegate = messageDelegate
		self.keepsUnknownMessages = keepsUnknownMessages
		self.backend = backend
		self.fitDecoder = FitFileDecoder(crcCheckingStrategy: .ignore, keepsUnknownMessages: keepsUnknownMessages)
	}
	
	public func readSummaryMessagesOnly() {
		read(filter: .summary)
	}

	/// Reads the file. The result is in `messages`.
	/// - Parameter filter: The messages to keep. Defaults to all messages.
	public func read(filter: AGFitReadFilter = .all) {
		
		// TODO: Return and Error.
		
		logger.debug("About to start read file")
		guard let fileData = try? Data(contentsOf: url) else {
			logger.error("Failed to open file \(self.url)")
			return
		}
		
		logger.debug("About to start decoding file")

		messages = []
		fieldDescriptions = []
		garminFieldDescriptions = []

		if backend == .garmin {
			readWithGarmin(fileData, filter: filter)
			return
		}

		do {
			try fitDecoder.decode(data: fileData, messages: filter.messageTypes) { [weak self] fitMessage in
				let message = AGFitMessage(fitMessage)
				self?.messages.append(message)
				self?.messageDelegate?.receivedMessage(message: message)
			}
		}
		
		catch {
			logger.debug("Failed to decode")
		}

		fieldDescriptions = fitDecoder.fieldDescriptions

		logger.debug("decoding file finished")
	}

	/// Decodes the file with the Garmin FIT SDK.
	///
	/// The field descriptions are in `garminFieldDescriptions`.
	private func readWithGarmin(_ fileData: Data, filter: AGFitReadFilter) {
		let reader = AGFitGarminReader(keepsUnknownMessages: keepsUnknownMessages, messageNumbers: filter.messageNumbers)
		reader.read(fileData)
		garminFieldDescriptions = reader.fieldDescriptions
		if let error = reader.error {
			logger.debug("The Garmin decoder stopped: \(error)")
		}
		for garminMessage in reader.messages {
			let message = AGFitMessage(garminMessage)
			messages.append(message)
			messageDelegate?.receivedMessage(message: message)
		}
		logger.debug("decoding file finished")
	}
}
