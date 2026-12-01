//
//  AGFitGarminMessage+Editing.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK

/// Changes to a Garmin message, and the message that the encoder writes.
///
/// The rules are the same as in AGFitCore 1.x, which used FitDataProtocol:
/// - A copied value is the stored value of the source. It is not calculated again.
/// - `copyFields` copies each developer field that this message does not have.
extension AGFitGarminMessage {

	// MARK: - Fields

	/// Sets a field to a profile value (scale and offset are applied), for example meters for a distance.
	/// Nil removes the field.
	func setValue(_ fieldNumber: UInt8, _ value: Any?) {
		guard let value else {
			removeFields([fieldNumber])
			return
		}
		do {
			try profileMesg.setFieldValue(fieldNum: fieldNumber, value: value)
		} catch {
			return
		}
		markChanged(fieldNumber)
	}

	/// Sets a field to profile values, one for each array element. An empty list removes the field.
	func setValues(_ fieldNumber: UInt8, _ values: [Any]) {
		guard values.isEmpty == false else {
			removeFields([fieldNumber])
			return
		}
		profileMesg.removeField(fieldNum: fieldNumber)
		for (index, value) in values.enumerated() {
			try? profileMesg.setFieldValue(fieldNum: fieldNumber, value: value, index: index)
		}
		markChanged(fieldNumber)
	}

	/// Moves the stored value of one field to another field. Nothing changes when `source` has no value.
	func moveValue(from source: UInt8, to target: UInt8) {
		guard let value = double(source) else { return }
		removeFields([source])
		setValue(target, value)
	}

	/// Removes the fields. A save does not write them.
	func removeFields(_ fieldNumbers: Set<UInt8>) {
		for fieldNumber in fieldNumbers {
			profileMesg.removeField(fieldNum: fieldNumber)
			if profileMesg !== mesg {
				mesg.removeField(fieldNum: fieldNumber)
			}
		}
		removedFields.formUnion(fieldNumbers)
		addedFields.subtract(fieldNumbers)
	}

	/// Copies each stored field of `source` that is not in `excluding`. A copied field replaces the field in this message.
	/// Also copies each developer field of `source` that this message does not have.
	///
	/// - Returns: The fields that the function copied.
	@discardableResult
	func copyFields(from source: AGFitGarminMessage, excluding: Set<UInt8> = []) -> AGFitCopiedFields {
		var copied: [UInt8] = []
		for fieldNumber in source.fieldNumbers where excluding.contains(fieldNumber) == false {
			guard let field = source.profileMesg.getField(fieldNum: fieldNumber) else { continue }
			profileMesg.setField(field: Field(field: field))
			markChanged(fieldNumber)
			copied.append(fieldNumber)
		}

		var copiedDeveloperFields: [AGFitDeveloperFieldKey] = []
		let present = Set(profileMesg.developerFields.map(Self.key))
		for developerField in source.profileMesg.developerFields where present.contains(Self.key(of: developerField)) == false {
			profileMesg.setDeveloperField(DeveloperField(developerField: developerField))
			copiedDeveloperFields.append(Self.key(of: developerField))
			if let value = AGFitGarminReader.developerValue(developerField) {
				developerValues.append(value)
			}
		}
		return AGFitCopiedFields(fieldNumbers: copied, developerFields: copiedDeveloperFields)
	}

	/// Adds a developer field value, as the field description `description` describes.
	///
	/// - Parameter value: A number, a string or an array, in the type of the field (for example `[Int16]` for `sint16` values).
	/// - Returns: True when the value was added.
	@discardableResult
	func addDeveloperData(_ value: Any, description: Mesg) -> Bool {
		let fieldDescription = FieldDescriptionMesg(mesg: description)
		guard let dataIndex = fieldDescription.getDeveloperDataIndex() else { return false }
		let developerDataId = DeveloperDataIdMesg()
		try? developerDataId.setDeveloperDataIndex(dataIndex)
		let field = DeveloperField(fieldDescription: fieldDescription, developerDataIdMesg: developerDataId)
		let values: [Any] = value is String ? [value] : (value as? [Any] ?? [value])
		for (index, item) in values.enumerated() {
			do {
				try field.setValue(index: index, value: item)
			} catch {
				return false
			}
		}
		profileMesg.setDeveloperField(field)
		if let decoded = AGFitGarminReader.developerValue(field) {
			developerValues.append(decoded)
		}
		return true
	}

	private func markChanged(_ fieldNumber: UInt8) {
		removedFields.remove(fieldNumber)
		if definition?.fieldDefinitions.contains(where: { $0.num == fieldNumber }) == true {
			editedFields.insert(fieldNumber)
		} else {
			addedFields.insert(fieldNumber)
		}
	}

	private static func key(of field: DeveloperField) -> AGFitDeveloperFieldKey {
		AGFitDeveloperFieldKey(dataIndex: field.developerFieldDefinition.developerDataIndex,
							   fieldNumber: field.developerFieldDefinition.fieldDefinitionNumber)
	}

	// MARK: - New messages

	/// A new message with no fields, of the profile message type `number`, for example `.session`.
	static func new(_ number: MesgNum) -> AGFitGarminMessage {
		let name = Factory.createMesg(mesgNum: number.rawValue).name
		return AGFitGarminMessage(newMessage: Factory.createDefaultMesg(mesgName: name, mesgNum: number.rawValue))
	}

	/// Sets a date field. Nil removes the field.
	func setDate(_ fieldNumber: UInt8, _ date: Date?) {
		setValue(fieldNumber, date.map(AGFitGarminValue.fitTime))
	}

	/// A new message with copies of the stored fields and the developer fields of this message.
	///
	/// - Parameter messageNumber: The global message number of the new message, for example 20 to make a Record
	///   from a Paused Record. Nil keeps the number.
	func copy(messageNumber: UInt16? = nil) -> AGFitGarminMessage {
		let number = messageNumber ?? globalNumber
		let name = number == Self.pausedRecordNumber ? "unknown" : profileMesg.name
		let copy = Factory.createDefaultMesg(mesgName: name, mesgNum: number)
		for fieldNumber in fieldNumbers {
			if let field = profileMesg.getField(fieldNum: fieldNumber) {
				copy.setField(field: Field(field: field))
			}
		}
		for developerField in profileMesg.developerFields {
			copy.setDeveloperField(DeveloperField(developerField: developerField))
		}
		return AGFitGarminMessage(mesg: copy, definition: nil, developerValues: developerValues)
	}

	// MARK: - Encode

	/// The field with its text padded with 0 bytes to the size in the file, for a string field that no edit changed.
	///
	/// The encoder writes a string at its own length. A device can store a string in a larger fixed size
	/// (for example 16 bytes for a serial number), so the padding keeps the size of the field.
	private func paddedToStoredSize(_ field: Field) -> Field {
		let fieldNumber = field.getNum()
		guard field.getBaseType() == .STRING, field.count == 1,
			  editedFields.contains(fieldNumber) == false, addedFields.contains(fieldNumber) == false,
			  let fieldDefinition = definition?.fieldDefinitions.first(where: { $0.num == fieldNumber }),
			  let text = field.getRawValue(index: 0) as? String,
			  // The encoder writes an empty or all-zero string as the invalid value (one 0 byte), so do not pad it.
			  text.isEmpty == false else {
			return field
		}
		let padding = Int(fieldDefinition.size) - text.utf8.count - 1
		guard padding > 0 else { return field }
		let padded = Field(field: field)
		try? padded.setValue(index: 0, value: text + String(repeating: "\0", count: padding))
		return padded
	}

	/// The message that the encoder writes: the stored fields and, if `includesDeveloperFields`, the developer fields.
	///
	/// The expanded component fields are not in it, so a save does not add fields. A Paused Record keeps the number 65280.
	func encodedMesg(includesDeveloperFields: Bool = true) -> Mesg {
		let name = globalNumber == Self.pausedRecordNumber ? "unknown" : profileMesg.name
		let encoded = Factory.createDefaultMesg(mesgName: name, mesgNum: globalNumber)
		for fieldNumber in fieldNumbers {
			if let field = profileMesg.getField(fieldNum: fieldNumber) {
				encoded.setField(field: paddedToStoredSize(field))
			}
		}
		if includesDeveloperFields {
			for developerField in profileMesg.developerFields {
				encoded.setDeveloperField(developerField)
			}
		}
		return encoded
	}
}
