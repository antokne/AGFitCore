//
//  GarminCanonicalDecoder.swift
//  GarminFitSpikeTests
//

import Foundation
import FITSwiftSDK

/// Decodes a FIT file with the Garmin FIT Swift SDK, and makes canonical messages.
final class GarminCanonicalDecoder: MesgListener {

	/// The result of one decode.
	struct Result {
		var messages: [CanonicalMessage]
		/// The decoded Garmin messages, in file order.
		var rawMessages: [Mesg]
		/// The error that stopped the decode, if any. The messages before the error are in `messages`.
		var error: Error?
		/// The messages that had expanded component fields. The canonical form does not include those fields.
		var expandedFieldCount: Int
		/// The time of the decode only, without the canonical form.
		var decodeSeconds: Double
	}

	private var rawMessages: [Mesg] = []

	func onMesg(_ mesg: Mesg) throws {
		rawMessages.append(mesg)
	}

	/// Decodes the data.
	///
	/// - Parameters:
	///   - data: The FIT file.
	///   - checksCrc: When false, a CRC error does not stop the decode. The decoder checks the CRC after all messages.
	///   - hints: The base types of the fields, from the definition messages. Nil reads them from the data.
	static func decode(_ data: Data, checksCrc: Bool = true, hints: FileTypeHints? = nil) -> Result {
		let hints = hints ?? FileTypeHints.read(data)
		let listener = GarminCanonicalDecoder()
		let decoder = Decoder(stream: FITSwiftSDK.InputStream(data: data))
		decoder.addMesgListener(listener)
		var decodeError: Error?
		let (_, decodeSeconds) = SpikeSupport.timed {
			do {
				try decoder.read()
			} catch {
				decodeError = error
			}
		}
		if checksCrc == false, case Decoder.DecoderError.crcFailed? = decodeError {
			decodeError = nil
		}
		var expanded = 0
		let messages = listener.rawMessages.map { mesg -> CanonicalMessage in
			let (canonical, hadExpanded) = canonicalMessage(mesg, hints: hints)
			if hadExpanded { expanded += 1 }
			return canonical
		}
		return Result(messages: messages, rawMessages: listener.rawMessages, error: decodeError, expandedFieldCount: expanded, decodeSeconds: decodeSeconds)
	}

	/// Makes the canonical form of one Garmin message. Expanded component fields are not included.
	static func canonicalMessage(_ mesg: Mesg, hints: FileTypeHints) -> (CanonicalMessage, hadExpandedFields: Bool) {
		let stored = Mesg(mesg: mesg)
		let countBefore = stored.getFields().count
		stored.removeExpandedFields()
		let hadExpanded = stored.getFields().count != countBefore

		var canonical = CanonicalMessage(messageNumber: stored.mesgNum)
		let definition = MesgDefinition(mesg: stored)

		for fieldDefinition in definition.fieldDefinitions {
			guard let field = stored.getField(fieldNum: fieldDefinition.num) else { continue }
			let baseType = field.getBaseType()
			let type = hints.type(messageNumber: stored.mesgNum, fieldNumber: fieldDefinition.num)
				?? CanonicalElementType.profile(messageNumber: stored.mesgNum, fieldNumber: fieldDefinition.num)
				?? CanonicalElementType(baseType: baseType)
			let bytes = storedBytes(of: field, baseType: baseType, size: Int(fieldDefinition.size))
			canonical.set(fieldDefinition.num, bytes: bytes, elementType: type)
		}

		for (developerField, developerDefinition) in zip(stored.developerFields, definition.developerFieldDefinitions) {
			let baseType = developerField.getBaseType()
			let key = CanonicalDeveloperKey(dataIndex: developerField.developerFieldDefinition.developerDataIndex,
											fieldNumber: developerField.developerFieldDefinition.fieldDefinitionNumber)
			let bytes = storedBytes(of: developerField, baseType: baseType, size: Int(developerDefinition.size))
			canonical.setDeveloper(key, bytes: bytes, elementType: CanonicalElementType(baseType: baseType))
		}
		return (canonical, hadExpanded)
	}

	/// The stored bytes of a field, in little-endian order.
	static func storedBytes(of field: FieldBase, baseType: BaseType, size: Int) -> [UInt8] {
		if baseType == .STRING {
			var strings: [String] = []
			var index = 0
			while let value = field.getRawValue(index: index) as? String {
				strings.append(value)
				index += 1
			}
			return Array(strings.joined(separator: "\0").utf8)
		}
		let type = CanonicalElementType(baseType: baseType)
		let count = max(size / type.size, 1)
		return (0..<count).flatMap { bytes(of: field.getRawValue(index: $0), type: type) }
	}

	private static func bytes(of value: Any?, type: CanonicalElementType) -> [UInt8] {
		switch value {
		case let value as UInt8: CanonicalBytes.littleEndian(value)
		case let value as Int8: CanonicalBytes.littleEndian(value)
		case let value as UInt16: CanonicalBytes.littleEndian(value)
		case let value as Int16: CanonicalBytes.littleEndian(value)
		case let value as UInt32: CanonicalBytes.littleEndian(value)
		case let value as Int32: CanonicalBytes.littleEndian(value)
		case let value as UInt64: CanonicalBytes.littleEndian(value)
		case let value as Int64: CanonicalBytes.littleEndian(value)
		case let value as Float32: CanonicalBytes.littleEndian(value)
		case let value as Float64: CanonicalBytes.littleEndian(value)
		default: type.invalidElement
		}
	}
}
