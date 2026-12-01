//
//  AGFitGarminReader.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK

/// Decodes a FIT file with the Garmin FIT SDK. `AGFitReader` uses it.
///
/// The rules are the same as the reader of AGFitCore 1.x, which used FitDataProtocol:
/// - A CRC error does not stop the decode. The decoder sends all messages, then throws `crcFailed`.
/// - Field description messages (206) are not in `messages`.
/// - Messages that are not in the profile are kept only when `keepsUnknownMessages` is true.
///   A Paused Record (65280) is always kept.
/// - The SDK removes a field or a developer field when all its values are invalid. The reader adds it again,
///   with invalid values, so the message has all the fields of the file. FitDataProtocol kept them too, and a save writes them.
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
			// The decoder checks the CRC after it sent all messages. FitDataProtocol ignored a bad CRC too.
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
		if let definition {
			Self.restoreInvalidFields(of: mesg, definition: definition)
		}
		let message = AGFitGarminMessage(mesg: mesg,
										 definition: definition,
										 developerValues: developerValues(of: mesg, definition: definition))
		messages.append(message)
	}

	/// Adds each field of the definition that the SDK removed because all its values are invalid.
	static func restoreInvalidFields(of mesg: Mesg, definition: MesgDefinition) {
		for fieldDefinition in definition.fieldDefinitions where mesg.getField(fieldNum: fieldDefinition.num) == nil {
			let baseType = fieldDefinition.baseType
			var field = AGFitGarminProfileFields.field(mesgNum: mesg.mesgNum, fieldNum: fieldDefinition.num)
			if field?.getBaseType() != baseType {
				field = Factory.createDefaultField(fieldNum: fieldDefinition.num, baseType: baseType)
			}
			guard let field else { continue }
			let count = baseType == .STRING ? 1 : max(Int(fieldDefinition.size) / Int(baseType.byteSize), 1)
			for _ in 0..<count {
				try? field.addRawValue(baseType.invalidRawValue)
			}
			mesg.setField(field: field)
		}

		let present = Set(mesg.developerFields.map { DeveloperKey(dataIndex: $0.developerFieldDefinition.developerDataIndex,
																	fieldNumber: $0.developerFieldDefinition.fieldDefinitionNumber) })
		for fieldDefinition in definition.developerFieldDefinitions where fieldDefinition.fieldDescriptionMesg != nil {
			let key = DeveloperKey(dataIndex: fieldDefinition.developerDataIndex, fieldNumber: fieldDefinition.fieldDefinitionNumber)
			guard present.contains(key) == false else { continue }
			let field = DeveloperField(def: fieldDefinition)
			let baseType = field.getBaseType()
			let count = baseType == .STRING ? 1 : max(Int(fieldDefinition.size) / Int(baseType.byteSize), 1)
			for _ in 0..<count {
				try? field.addRawValue(baseType.invalidRawValue)
			}
			mesg.setDeveloperField(field)
		}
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

	/// The developer values of `mesg`, in the order of the field descriptions, as FitDataProtocol gave them.
	private func developerValues(of mesg: Mesg, definition: MesgDefinition?) -> [AGFitDeveloperValue] {
		let entries: [(order: Int, value: AGFitDeveloperValue)] = mesg.developerFields.compactMap { field in
			let key = DeveloperKey(dataIndex: field.developerFieldDefinition.developerDataIndex,
								   fieldNumber: field.developerFieldDefinition.fieldDefinitionNumber)
			return Self.developerValue(field).map { (developerFieldOrder[key] ?? Int.max, $0) }
		}
		// A stable sort: fields with the same order keep the order of the message.
		return entries.enumerated()
			.sorted { ($0.element.order, $0.offset) < ($1.element.order, $1.offset) }
			.map(\.element.value)
	}

	/// One developer value. A number is a `Double`, an array of `uint8` or `sint16` is `[UInt8]` or `[Int16]`,
	/// other arrays are `[Double]`, and text is a `String`. These are the types that FitDataProtocol gave.
	///
	/// As in AGFitCore 1.x, an array of invalid `uint8` or `sint16` values is kept (the radar code checks for it),
	/// and an invalid single value is nil.
	static func developerValue(_ field: DeveloperField) -> AGFitDeveloperValue? {
		var rawValues: [Any] = []
		while let raw = field.getRawValue(index: rawValues.count) {
			rawValues.append(raw)
		}
		guard rawValues.isEmpty == false else { return nil }
		let name = field.getName().isEmpty ? nil : field.getName()
		let units = field.getUnits().isEmpty ? nil : field.getUnits()
		let baseType = field.getBaseType()

		let value: Any
		if baseType == .STRING {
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
				let numbers = (0..<rawValues.count).compactMap { field.getValue(index: $0).flatMap(AGFitGarminValue.double) }
				guard numbers.isEmpty == false else { return nil }
				value = numbers
			}
		}
		return AGFitDeveloperValue(fieldName: name, units: units, value: value)
	}
}
