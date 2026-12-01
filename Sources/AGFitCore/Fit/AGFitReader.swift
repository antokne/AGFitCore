//
//  AGFitReader.swift
//  FitViewer
//
//  Created by Antony Gardiner on 6/09/18.
//  Copyright © 2018 Antokne. All rights reserved.
//

import Foundation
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

	/// The developer field descriptions of the file.
	///
	/// The decoder does not put these messages in `messages`. An `AGFitWriter` needs them to write developer data.
	private(set) var fieldDescriptions: [AGFitFieldDescription] = []

	/// The error that stopped the decode, if any. The messages before the error are in `messages`.
	private(set) public var error: Error?

	private let keepsUnknownMessages: Bool

	/// Makes a reader. The Garmin FIT Swift SDK decodes the file.
	/// - Parameters:
	///   - fileUrl: The FIT file to read.
	///   - messageDelegate: Gets each message while the reader decodes the file.
	///   - keepsUnknownMessages: When true, the reader keeps messages that are not in the FIT profile.
	///     Use true when you must write the file again with all its data. Defaults to false.
	///     The reader always keeps Paused Records (65280).
	public init(fileUrl: URL,
				messageDelegate: AGFitReaderProtocol? = nil,
				keepsUnknownMessages: Bool = false) {
		self.url = fileUrl
		self.messageDelegate = messageDelegate
		self.keepsUnknownMessages = keepsUnknownMessages
	}
	
	public func readSummaryMessagesOnly() {
		read(filter: .summary)
	}

	/// Reads the file. The result is in `messages`.
	///
	/// A bad CRC does not stop the read. See `AGFitGarminReader`.
	/// - Parameter filter: The messages to keep. Defaults to all messages.
	public func read(filter: AGFitReadFilter = .all) {
		messages = []
		fieldDescriptions = []
		error = nil

		logger.debug("About to start read file")
		guard let fileData = try? Data(contentsOf: url) else {
			logger.error("Failed to open file \(self.url)")
			return
		}

		logger.debug("About to start decoding file")
		let reader = AGFitGarminReader(keepsUnknownMessages: keepsUnknownMessages, messageNumbers: filter.messageNumbers)
		reader.read(fileData)
		fieldDescriptions = reader.fieldDescriptions.map(AGFitFieldDescription.init(garminMessage:))
		if let error = reader.error {
			self.error = error
			logger.debug("The decoder stopped: \(error)")
		}
		for garminMessage in reader.messages {
			let message = AGFitMessage(garminMessage)
			messages.append(message)
			messageDelegate?.receivedMessage(message: message)
		}
		logger.debug("decoding file finished")
	}
}
