//
//  SpikeSaving.swift
//  GarminFitSpikeTests
//

import Foundation
import FITSwiftSDK
import FitDataProtocol
import AGFitCore

/// Read and save helpers for the round-trip and Paused Record tests.
enum SpikeSaving {

	/// Reads the data with `AGFitReader`, as the app does.
	static func forkRead(_ data: Data) throws -> AGFitReader {
		let url = FileManager.default.temporaryDirectory.appending(path: "spike-\(UUID().uuidString).fit")
		try data.write(to: url)
		defer { try? FileManager.default.removeItem(at: url) }
		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true)
		reader.read()
		return reader
	}

	/// Saves the messages with `AGFitWriter`, as the app does.
	static func forkSave(messages: [FitMessage], fieldDescriptions: [FieldDescriptionMessage]) throws -> Data {
		let url = FileManager.default.temporaryDirectory.appending(path: "spike-\(UUID().uuidString).fit")
		defer { try? FileManager.default.removeItem(at: url) }
		if let error = AGFitWriter(fileURL: url).write(messages: messages, fieldDescriptions: fieldDescriptions) {
			throw error
		}
		return try Data(contentsOf: url)
	}

	/// Decodes the data with the Garmin SDK. CRC errors do not stop the decode.
	static func garminRead(_ data: Data) -> [Mesg] {
		GarminCanonicalDecoder.decode(data, checksCrc: false).rawMessages
	}

	/// Saves Garmin messages with the Garmin encoder. The expanded component fields are removed first.
	static func garminSave(_ messages: [Mesg]) -> Data {
		let encoder = Encoder()
		for message in messages {
			let stored = Mesg(mesg: message)
			stored.removeExpandedFields()
			encoder.write(mesg: stored)
		}
		return encoder.close()
	}
}
