//
//  AGFitReader.swift
//  FitViewer
//
//  Created by Antony Gardiner on 6/09/18.
//  Copyright © 2018 Antokne. All rights reserved.
//

import Foundation
import FitDataProtocol
import AGCore

public protocol AGFitReaderProtocol {
	func receivedMessage(message: FitMessage)
}

public class AGFitReader {
	
	public static var defaultMessages: [FitMessage.Type] {
		var messages = FitFileDecoder.defaultMessages
		messages.append(PausedMessage.self)
		return messages
	}
		
	private(set) public var url: URL
	
	private var messageDelegate: AGFitReaderProtocol?
	
	let logger = AGLogger(subsystem: "com.antokne.fitcore", category: "AGFitReader")

	/// All decoded messages, in the order of the file.
	///
	/// This list does not include field description messages. See `fieldDescriptions`.
	private(set) public var messages: [FitMessage] = []

	/// The developer field descriptions of the file.
	///
	/// The decoder does not put these messages in `messages`. An `AGFitWriter` needs them to write developer data.
	private(set) public var fieldDescriptions: [FieldDescriptionMessage] = []

	/// The developer data ID messages of the file. These are also in `messages`.
	public var developerDataIDs: [DeveloperDataIdMessage] {
		messages.compactMap { $0 as? DeveloperDataIdMessage }
	}

	private var fitDecoder: FitFileDecoder

	/// Makes a reader.
	/// - Parameters:
	///   - fileUrl: The FIT file to read.
	///   - messageDelegate: Gets each message while the reader decodes the file.
	///   - keepsUnknownMessages: When true, the reader keeps messages that have no decoder as `UnknownMessage`.
	///     Use true when you must write the file again with all its data. Defaults to false.
	public init(fileUrl: URL, messageDelegate: AGFitReaderProtocol? = nil, keepsUnknownMessages: Bool = false) {
		self.url = fileUrl
		self.messageDelegate = messageDelegate
		self.fitDecoder = FitFileDecoder(crcCheckingStrategy: .ignore, keepsUnknownMessages: keepsUnknownMessages)
	}
	
	public func readSummaryMessagesOnly() {
		read(messageTypes: [SessionMessage.self, LapMessage.self, DeviceInfoMessage.self])
	}

	/// Read  samples from url
	/// - Parameters:
	///   - url: url of file to load
	///   - sampleRate: number of samples to skip
	public func read(messageTypes: [FitMessage.Type] = AGFitReader.defaultMessages) {
		
		// TODO: Return and Error.
		
		logger.debug("About to start read file")
		guard let fileData = try? Data(contentsOf: url) else {
			logger.error("Failed to open file \(self.url)")
			return
		}
		
		logger.debug("About to start decoding file")

		messages = []
		fieldDescriptions = []

		do {
			try fitDecoder.decode(data: fileData, messages: messageTypes) { [weak self] message in
				
				self?.messages.append(message)
				
				if let messageDelegate = self?.messageDelegate {
					messageDelegate.receivedMessage(message: message)
				}
			}
		}
		
		catch {
			logger.debug("Failed to decode")
		}

		fieldDescriptions = fitDecoder.fieldDescriptions

		logger.debug("decoding file finished")
	}
}
