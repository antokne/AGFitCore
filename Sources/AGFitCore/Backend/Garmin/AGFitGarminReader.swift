//
//  AGFitGarminReader.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK

/// Decodes a FIT file with the Garmin FIT SDK. `AGFitReader` uses it for the Garmin backend.
///
/// The rules are the same as the fork reader:
/// - A CRC error does not stop the decode. The decoder sends all messages, then throws `crcFailed`.
/// - Field description messages (206) are not in `messages`.
/// - Messages that are not in the profile are kept only when `keepsUnknownMessages` is true.
///   A Paused Record (65280) is always kept.
final class AGFitGarminReader: MesgListener, MesgDefinitionListener {

	/// The decoded messages, in file order.
	private(set) var messages: [AGFitGarminMessage] = []

	/// The field description messages, in file order.
	private(set) var fieldDescriptions: [Mesg] = []

	/// The error that stopped the decode, if any. The messages before the error are in `messages`.
	private(set) var error: Error?

	private let keepsUnknownMessages: Bool
	private let messageNumbers: Set<UInt16>?
	private var definitions: [UInt8: MesgDefinition] = [:]
	/// The stream that the decoder reads. The record header of each message gives its local message number.
	private var stream: FITSwiftSDK.InputStream?
	/// The stream position after the last record, so the start of the next record.
	private var recordStart = 0
	/// The order of each developer field description in the file, by (data index, field number).
	private var developerFieldOrder: [DeveloperKey: Int] = [:]

	/// Makes a reader.
	/// - Parameters:
	///   - keepsUnknownMessages: When true, keep messages that are not in the profile.
	///   - messageNumbers: The global message numbers to keep. Nil keeps all messages.
	init(keepsUnknownMessages: Bool, messageNumbers: Set<UInt16>?) {
		self.keepsUnknownMessages = keepsUnknownMessages
		self.messageNumbers = messageNumbers
	}

	/// Decodes `data`. The result is in `messages` and `fieldDescriptions`.
	func read(_ data: Data) {
		messages = []
		fieldDescriptions = []
		definitions = [:]
		developerFieldOrder = [:]
		error = nil

		let stream = FITSwiftSDK.InputStream(data: data)
		self.stream = stream
		defer { self.stream = nil }
		let decoder = Decoder(stream: stream)
		decoder.addMesgListener(self)
		decoder.addMesgDefinitionListener(self)
		do {
			try decoder.read()
		} catch Decoder.DecoderError.crcFailed {
			// The decoder checks the CRC after it sent all messages. The fork ignores a bad CRC too.
		} catch {
			self.error = error
		}
	}

	// MARK: - Listeners

	func onMesgDefinition(_ mesgDefinition: MesgDefinition) throws {
		definitions[mesgDefinition.localMesgNum.rawValue] = mesgDefinition
		recordStart = stream?.position ?? 0
	}

	func onMesg(_ mesg: Mesg) throws {
		// The decoder does not set `mesg.localMesgNum`. Read it from the record header of the message.
		let definition = localMessageNumber().flatMap { definitions[$0] }
		recordStart = stream?.position ?? 0

		if mesg.mesgNum == MesgNum.fieldDescription.rawValue {
			addFieldDescription(mesg)
			return
		}
		if let messageNumbers, messageNumbers.contains(mesg.mesgNum) == false {
			return
		}
		let isPaused = mesg.mesgNum == AGFitGarminMessage.pausedRecordNumber
		if mesg.name == "unknown", isPaused == false, keepsUnknownMessages == false {
			return
		}
		let message = AGFitGarminMessage(mesg: mesg,
										 definition: definition,
										 developerValues: developerValues(of: mesg, definition: definition))
		messages.append(message)
	}

	/// The local message number in the header of the record that starts at `recordStart`.
	private func localMessageNumber() -> UInt8? {
		guard let stream, recordStart < stream.count else { return nil }
		let header = stream[recordStart]
		// A normal header has bit 7 clear. Bits 0 to 3 are the local message number.
		guard header & 0x80 == 0 else { return nil }
		return header & 0x0F
	}

	// MARK: - Developer data

	private struct DeveloperKey: Hashable {
		let dataIndex: UInt8
		let fieldNumber: UInt8
	}

	private func addFieldDescription(_ mesg: Mesg) {
		fieldDescriptions.append(mesg)
		let description = FieldDescriptionMesg(mesg: mesg)
		guard let dataIndex = description.getDeveloperDataIndex(),
			  let fieldNumber = description.getFieldDefinitionNumber() else { return }
		let key = DeveloperKey(dataIndex: dataIndex, fieldNumber: fieldNumber)
		if developerFieldOrder[key] == nil {
			developerFieldOrder[key] = developerFieldOrder.count
		}
	}

	/// The developer values of `mesg`, in the order of the field descriptions, as the fork gives them.
	///
	/// The SDK removes a developer field when all its values are invalid. The definition still lists it,
	/// so the function adds it again with invalid values, as the fork does.
	private func developerValues(of mesg: Mesg, definition: MesgDefinition?) -> [AGFitDeveloperValue] {
		let fields = mesg.developerFields
		var entries: [(order: Int, value: AGFitDeveloperValue)] = []
		if let definition, definition.developerFieldDefinitions.isEmpty == false {
			for fieldDefinition in definition.developerFieldDefinitions {
				guard let description = fieldDefinition.fieldDescriptionMesg else { continue }
				let key = DeveloperKey(dataIndex: fieldDefinition.developerDataIndex, fieldNumber: fieldDefinition.fieldDefinitionNumber)
				let field = fields.first {
					$0.developerFieldDefinition.developerDataIndex == key.dataIndex
						&& $0.developerFieldDefinition.fieldDefinitionNumber == key.fieldNumber
				}
				let value: AGFitDeveloperValue?
				if let field {
					value = Self.developerValue(field)
				} else {
					value = Self.invalidDeveloperValue(description: description, size: Int(fieldDefinition.size))
				}
				if let value {
					entries.append((developerFieldOrder[key] ?? Int.max, value))
				}
			}
		} else {
			for field in fields {
				let key = DeveloperKey(dataIndex: field.developerFieldDefinition.developerDataIndex,
									   fieldNumber: field.developerFieldDefinition.fieldDefinitionNumber)
				if let value = Self.developerValue(field) {
					entries.append((developerFieldOrder[key] ?? Int.max, value))
				}
			}
		}
		// A stable sort: fields with the same order keep the order of the definition.
		return entries.enumerated()
			.sorted { ($0.element.order, $0.offset) < ($1.element.order, $1.offset) }
			.map(\.element.value)
	}

	/// One developer value. A number is a `Double`, an array of `uint8` or `sint16` is `[UInt8]` or `[Int16]`,
	/// other arrays are `[Double]`, and text is a `String`. These are the types that the fork gives.
	static func developerValue(_ field: DeveloperField) -> AGFitDeveloperValue? {
		var rawValues: [Any] = []
		while let raw = field.getRawValue(index: rawValues.count) {
			rawValues.append(raw)
		}
		let name = field.getName().isEmpty ? nil : field.getName()
		let units = field.getUnits().isEmpty ? nil : field.getUnits()
		let baseType = field.getBaseType()

		let value: Any
		if rawValues.isEmpty {
			return invalidValue(name: name, units: units, baseType: baseType, size: Int(field.developerFieldDefinition.size))
		} else if baseType == .STRING {
			guard let text = rawValues.compactMap({ $0 as? String }).first, text.isEmpty == false else { return nil }
			value = text
		} else if rawValues.count == 1 {
			guard let number = field.getValue(index: 0).flatMap(AGFitGarminValue.double) else { return nil }
			value = number
		} else {
			switch baseType {
			case .ENUM, .UINT8, .UINT8Z, .BYTE:
				value = rawValues.compactMap { $0 as? UInt8 }
			case .SINT16:
				value = rawValues.compactMap { $0 as? Int16 }
			default:
				value = (0..<rawValues.count).compactMap { field.getValue(index: $0).flatMap(AGFitGarminValue.double) }
			}
		}
		return AGFitDeveloperValue(fieldName: name, units: units, value: value)
	}

	/// The value of a developer field that the SDK removed because all its values are invalid.
	private static func invalidDeveloperValue(description: FieldDescriptionMesg, size: Int) -> AGFitDeveloperValue? {
		guard let typeId = description.getFitBaseTypeId()?.rawValue, let baseType = BaseType(rawValue: typeId) else { return nil }
		let name = description.getFieldName(index: 0).flatMap { $0.isEmpty ? nil : $0 }
		let units = description.getUnits(index: 0).flatMap { $0.isEmpty ? nil : $0 }
		return invalidValue(name: name, units: units, baseType: baseType, size: size)
	}

	/// An array of invalid values, as the fork gives it. The radar code checks for it (`radarDisconnectedRanges`).
	/// Nil for one value: the fork does not give an invalid single value.
	private static func invalidValue(name: String?, units: String?, baseType: BaseType, size: Int) -> AGFitDeveloperValue? {
		let count = size / Int(baseType.byteSize)
		guard count > 1 else { return nil }
		switch baseType {
		case .ENUM, .UINT8, .BYTE:
			return AGFitDeveloperValue(fieldName: name, units: units, value: [UInt8](repeating: 0xFF, count: count))
		case .UINT8Z:
			return AGFitDeveloperValue(fieldName: name, units: units, value: [UInt8](repeating: 0, count: count))
		case .SINT16:
			return AGFitDeveloperValue(fieldName: name, units: units, value: [Int16](repeating: Int16.max, count: count))
		default:
			return nil
		}
	}
}
