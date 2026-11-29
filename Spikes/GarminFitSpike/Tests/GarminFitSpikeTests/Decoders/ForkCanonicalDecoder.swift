//
//  ForkCanonicalDecoder.swift
//  GarminFitSpikeTests
//

import Foundation
import FitDataProtocol
import AGFitCore

/// Decodes a FIT file with the FitDataProtocol fork, and makes canonical messages.
enum ForkCanonicalDecoder {

	/// The result of one decode.
	struct Result {
		var messages: [CanonicalMessage]
		var rawMessages: [FitMessage]
		var fieldDescriptions: [FieldDescriptionMessage]
		var error: Error?
		/// The time of the decode only, without the canonical form.
		var decodeSeconds: Double
	}

	/// Decodes the data as `AGFitReader` does: CRC errors do not stop the decode, and unknown messages stay.
	///
	/// - Parameters:
	///   - data: The FIT file.
	///   - hints: The base types of the fields, from the definition messages. Nil reads them from the data.
	static func decode(_ data: Data, hints: FileTypeHints? = nil) -> Result {
		let hints = hints ?? FileTypeHints.read(data)
		var decoder = FitFileDecoder(crcCheckingStrategy: .ignore, keepsUnknownMessages: true)
		var messages: [FitMessage] = []
		var decodeError: Error?
		let (_, decodeSeconds) = SpikeSupport.timed {
			do {
				try decoder.decode(data: data, messages: AGFitReader.defaultMessages) { messages.append($0) }
			} catch {
				decodeError = error
			}
		}
		let descriptions = decoder.fieldDescriptions
		var developerTypes: [CanonicalDeveloperKey: CanonicalElementType] = [:]
		for description in descriptions {
			guard let raw = description.baseInfo?.type.rawValue, let type = FileTypeHints.elementType(forkBaseType: raw),
				  let index = description.dataIndex, let number = description.definitionNumber else { continue }
			developerTypes[CanonicalDeveloperKey(dataIndex: index, fieldNumber: number)] = type
		}
		// The decoder does not put field descriptions in the message list. Add them, so the comparison sees them.
		let canonical = (messages + descriptions).map { canonicalMessage($0, hints: hints, developerTypes: developerTypes) }
		return Result(messages: canonical, rawMessages: messages, fieldDescriptions: descriptions, error: decodeError, decodeSeconds: decodeSeconds)
	}

	/// Makes the canonical form of one fork message.
	static func canonicalMessage(_ message: FitMessage,
								 hints: FileTypeHints,
								 developerTypes: [CanonicalDeveloperKey: CanonicalElementType]) -> CanonicalMessage {
		var canonical = CanonicalMessage(messageNumber: message.globalNumber)
		let isBigEndian = message.byteOrder == .big
		for field in message.fieldNumbers {
			guard let data = message.rawData(for: field) else { continue }
			let type = hints.type(messageNumber: message.globalNumber, fieldNumber: field)
				?? CanonicalElementType.profile(messageNumber: message.globalNumber, fieldNumber: field)
				?? .bytes
			canonical.set(field, bytes: littleEndian(Array(data), type: type, isBigEndian: isBigEndian), elementType: type)
		}
		for key in message.developerFieldKeys {
			guard let data = message.rawDeveloperData(for: key) else { continue }
			let canonicalKey = CanonicalDeveloperKey(dataIndex: key.dataIndex, fieldNumber: key.fieldNumber)
			let type = developerTypes[canonicalKey] ?? .bytes
			canonical.setDeveloper(canonicalKey, bytes: littleEndian(Array(data), type: type, isBigEndian: isBigEndian), elementType: type)
		}
		return canonical
	}

	private static func littleEndian(_ bytes: [UInt8], type: CanonicalElementType, isBigEndian: Bool) -> [UInt8] {
		guard isBigEndian, type.size > 1, bytes.count % type.size == 0 else { return bytes }
		return stride(from: 0, to: bytes.count, by: type.size).flatMap { bytes[$0..<$0 + type.size].reversed() }
	}
}
