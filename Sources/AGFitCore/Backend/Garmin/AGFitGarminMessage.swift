//
//  AGFitGarminMessage.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK

/// One message that the Garmin FIT SDK decoded, with the definition message that the decoder used for it.
///
/// `AGFitMessage` holds this type when the Garmin backend reads the file. The typed messages read
/// their field values through the functions here. All values are the profile values: scale and offset are applied.
///
/// `AGFitGarminMessage+Editing` changes the fields and makes the message for the encoder.
final class AGFitGarminMessage {

	/// The global message number of a Paused Record. The Garmin profile does not have this message.
	static let pausedRecordNumber: UInt16 = 65280

	/// The decoded or new message. A decoded message has the expanded component fields
	/// (for example `enhanced_speed` from `speed`). They are not in `fieldNumbers`.
	let mesg: Mesg

	/// The definition message that the decoder used for `mesg`. Nil for a new message.
	let definition: MesgDefinition?

	/// The developer field values. For a decoded message, they are in the order of the field descriptions in the file.
	var developerValues: [AGFitDeveloperValue]

	/// The fields that an edit added to the stored fields, and the fields that an edit removed.
	var addedFields: Set<UInt8> = [] {
		didSet { cachedFieldNumbers = nil }
	}
	var removedFields: Set<UInt8> = [] {
		didSet { cachedFieldNumbers = nil }
	}

	/// The fields of the definition whose values an edit changed. Their stored size can be different now.
	var editedFields: Set<UInt8> = []

	private var cachedFieldNumbers: [UInt8]?

	init(mesg: Mesg, definition: MesgDefinition?, developerValues: [AGFitDeveloperValue]) {
		self.mesg = mesg
		self.definition = definition
		self.developerValues = developerValues
	}

	/// A new message, for example a rebuilt Lap. It has no definition, so all its fields are stored fields.
	convenience init(newMessage mesg: Mesg) {
		self.init(mesg: mesg, definition: nil, developerValues: mesg.developerFields.compactMap(AGFitGarminReader.developerValue))
	}

	// MARK: - Identity

	var globalNumber: UInt16 {
		mesg.mesgNum
	}

	/// True when the Garmin profile does not have the message. The fields have no names, no units and scale 1.
	var isUnknown: Bool {
		mesg.name == "unknown"
	}

	var isBigEndian: Bool {
		definition?.endianness == .big
	}

	/// The profile name of the message, for example "FileCreator". "unknown" for a message that is not in the profile.
	var profileName: String {
		mesg.name
	}

	/// The message that the typed getters read.
	///
	/// For a Paused Record, this is a Record (20) with the same stored values and the Record profile fields.
	/// For other messages, it is `mesg`.
	private(set) lazy var profileMesg: Mesg = {
		globalNumber == Self.pausedRecordNumber ? Self.record(from: mesg) : mesg
	}()

	// MARK: - Stored fields

	/// The numbers of the stored fields, sorted. Expanded component fields are not included.
	///
	/// For a decoded message, these are the fields of the definition, with the changes of the edits.
	/// For a new message, these are all its fields.
	var fieldNumbers: [UInt8] {
		if let cachedFieldNumbers {
			return cachedFieldNumbers
		}
		var numbers = Set(definition?.fieldDefinitions.map(\.num) ?? profileMesg.getFields().map { $0.getNum() })
		numbers.formUnion(addedFields)
		numbers.subtract(removedFields)
		let result = numbers.filter { profileMesg.getField(fieldNum: $0) != nil }.sorted()
		cachedFieldNumbers = result
		return result
	}

	/// True when the field is a stored field, not an expanded component field.
	func isStored(_ fieldNumber: UInt8) -> Bool {
		fieldNumbers.contains(fieldNumber)
	}

	/// The stored bytes of a field, in the byte order of the message.
	func rawData(for fieldNumber: UInt8) -> Data? {
		guard isStored(fieldNumber), let field = profileMesg.getField(fieldNum: fieldNumber) else { return nil }
		let baseType = field.getBaseType()
		let size: Int
		if editedFields.contains(fieldNumber) == false, addedFields.contains(fieldNumber) == false,
		   let fieldDefinition = definition?.fieldDefinitions.first(where: { $0.num == fieldNumber }) {
			size = Int(fieldDefinition.size)
		} else {
			size = AGFitGarminRawBytes.size(of: field)
		}
		return AGFitGarminRawBytes.data(of: field, size: size, baseType: baseType, bigEndian: isBigEndian)
	}

	/// The stored value of a numeric field that holds one value, with no scale and no offset.
	/// Nil for the invalid value, for a string and for an array.
	func rawNumericValue(for fieldNumber: UInt8) -> Double? {
		guard isStored(fieldNumber),
			  let field = profileMesg.getField(fieldNum: fieldNumber),
			  field.getBaseType() != .STRING,
			  field.count == 1,
			  let raw = field.getRawValue(index: 0),
			  field.getBaseType().isInvalidValue(raw) == false else {
			return nil
		}
		return AGFitGarminValue.double(raw)
	}

	// MARK: - Typed values

	/// The profile value of a field (scale and offset applied), or nil when the field is not set or invalid.
	func value(_ fieldNumber: UInt8, index: Int = 0) -> Any? {
		profileMesg.getFieldValue(fieldNum: fieldNumber, index: index)
	}

	func double(_ fieldNumber: UInt8, index: Int = 0) -> Double? {
		value(fieldNumber, index: index).flatMap(AGFitGarminValue.double)
	}

	/// The value of an integer field, or nil when it does not fit in `T`.
	func integer<T: BinaryInteger>(_ fieldNumber: UInt8, as type: T.Type = T.self) -> T? {
		double(fieldNumber).flatMap { T(exactly: $0) }
	}

	func string(_ fieldNumber: UInt8) -> String? {
		guard let text = value(fieldNumber) as? String, text.isEmpty == false else { return nil }
		return text
	}

	/// A `date_time` or `local_date_time` field.
	///
	/// A local time is also counted from the FIT epoch, with no change for the time zone. The fork does the same.
	func date(_ fieldNumber: UInt8) -> Date? {
		double(fieldNumber).map(AGFitGarminValue.date)
	}

	/// The value with the profile units of the field, changed to a Foundation unit with `AGFitGarminUnits`.
	///
	/// Nil when the field is not set, or when the table has no unit of type `U` for the profile units.
	func measurement<U: Unit>(_ fieldNumber: UInt8, as type: U.Type = U.self) -> Measurement<U>? {
		guard let value = double(fieldNumber) else { return nil }
		let units = profileUnits(fieldNumber)
		guard let unit = AGFitGarminUnits.unit(for: units) as? U else { return nil }
		return Measurement(value: AGFitGarminUnits.value(value, profileUnits: units), unit: unit)
	}

	/// The value in `unit`. Use it for a field that has no profile units (for example the intensity factor).
	func measurement<U: Unit>(_ fieldNumber: UInt8, unit: U) -> Measurement<U>? {
		double(fieldNumber).map { Measurement(value: $0, unit: unit) }
	}

	/// The first field of `fieldNumbers` that has a value. For example the enhanced speed, then the speed.
	///
	/// A field that the file stores comes before an expanded component field. The SDK truncates
	/// when it expands a component (for example 8.024 m/s `speed` gives 8.023 m/s `enhanced_speed`).
	func measurement<U: Unit>(first fieldNumbers: [UInt8], as type: U.Type = U.self) -> Measurement<U>? {
		let stored = fieldNumbers.filter(isStored)
		return (stored + fieldNumbers).lazy.compactMap { self.measurement($0, as: type) }.first
	}

	/// All valid values of an array field, each with the profile units.
	func measurements<U: Unit>(_ fieldNumber: UInt8, as type: U.Type = U.self) -> [Measurement<U>] {
		guard let field = profileMesg.getField(fieldNum: fieldNumber) else { return [] }
		let units = field.getUnits()
		guard let unit = AGFitGarminUnits.unit(for: units) as? U else { return [] }
		return (0..<field.count).compactMap { index in
			field.getValue(index: index).flatMap(AGFitGarminValue.double).map {
				Measurement(value: AGFitGarminUnits.value($0, profileUnits: units), unit: unit)
			}
		}
	}

	/// The stored value of an enum field, with no name.
	func enumValue(_ fieldNumber: UInt8) -> AGFitEnumValue? {
		rawInteger(fieldNumber).map { AGFitEnumValue(rawValue: $0) }
	}

	/// The stored value of an enum field and its display name. Nil when `name` does not know the value.
	func enumValue(_ fieldNumber: UInt8, name: (Int) -> String?) -> AGFitEnumValue? {
		guard let value = rawInteger(fieldNumber), let text = name(value) else { return nil }
		return AGFitEnumValue(rawValue: value, name: text)
	}

	/// The stored value of an integer field, with no scale and no offset.
	///
	/// Use it where the fork gives the stored value, for example `software_version` (the profile scale is 100).
	func rawInteger(_ fieldNumber: UInt8) -> Int? {
		guard let field = profileMesg.getField(fieldNum: fieldNumber),
			  let raw = field.getRawValue(index: 0),
			  field.getBaseType().isInvalidValue(raw) == false else {
			return nil
		}
		return AGFitGarminValue.double(raw).flatMap { Int(exactly: $0) }
	}

	/// A `manufacturer` field, with the display name from the profile.
	func manufacturer(_ fieldNumber: UInt8) -> AGFitManufacturer? {
		integer(fieldNumber, as: UInt16.self).map { AGFitManufacturer(id: $0, name: AGFitGarminNames.manufacturer(Int($0))) }
	}

	/// The stored bytes of a `byte` array field, or nil when the file does not have the field.
	/// All bytes can be the invalid value 0xFF, as the fork gives them.
	func bytes(_ fieldNumber: UInt8) -> Data? {
		rawData(for: fieldNumber)
	}

	/// The profile units of a field, or "" when the field is not set.
	func profileUnits(_ fieldNumber: UInt8) -> String {
		profileMesg.getField(fieldNum: fieldNumber)?.getUnits() ?? ""
	}

	// MARK: - Field list

	/// The name, value and units of each stored field, in field number order, from the profile.
	///
	/// The timeline shows this list for a message type that has no typed message text.
	/// The names are the profile names, for example `software_version`. Invalid values are not in the list.
	var profileNameValues: [NameValueUnitType] {
		fieldNumbers.compactMap { fieldNumber in
			guard let field = profileMesg.getField(fieldNum: fieldNumber) else { return nil }
			let values = (0..<field.count).compactMap { field.getValue(index: $0) }
			guard values.isEmpty == false else { return nil }
			let text = values.count == 1 ? AGFitGarminValue.text(values[0]) : "[" + values.map(AGFitGarminValue.text).joined(separator: ", ") + "]"
			let units = field.getUnits()
			// A field that the profile does not have is "unknown". Show its number, as for an unknown message.
			let name = field.getName() == "unknown" ? "f\(fieldNumber)" : AGFitGarminValue.snakeCase(field.getName())
			return NameValueUnitType(name: name, value: text, unit: units.isEmpty ? nil : units)
		}
	}

	// MARK: - Paused Records

	/// A Record with the stored values and developer fields of a Paused Record.
	///
	/// The decoder gives a Paused Record as an unknown message, with untyped fields (scale 1, no names).
	/// This function makes the Record profile fields, so that scale, offset and units are correct.
	/// The new fields have only the stored values. The decoder did not expand the components of the unknown fields.
	/// A field keeps its untyped form when the profile does not have it or has a different base type.
	static func record(from paused: Mesg) -> Mesg {
		let record = Factory.createDefaultMesg(mesgName: "Record", mesgNum: MesgNum.record.rawValue)
		for source in paused.getFields() {
			guard let field = AGFitGarminProfileFields.field(mesgNum: MesgNum.record.rawValue, fieldNum: source.getNum()),
				  field.getBaseType() == source.getBaseType() else {
				record.setField(field: Field(field: source))
				continue
			}
			for index in 0..<source.count {
				try? field.addRawValue(source.getRawValue(index: index))
			}
			record.setField(field: field)
		}
		for developerField in paused.developerFields {
			record.setDeveloperField(DeveloperField(developerField: developerField))
		}
		return record
	}
}

extension BaseType {
	/// The size of one value in bytes.
	var byteSize: UInt8 {
		switch self {
		case .ENUM, .SINT8, .UINT8, .STRING, .UINT8Z, .BYTE: 1
		case .SINT16, .UINT16, .UINT16Z: 2
		case .SINT32, .UINT32, .FLOAT32, .UINT32Z: 4
		case .FLOAT64, .SINT64, .UINT64, .UINT64Z: 8
		}
	}

	/// The invalid value of this base type, in the Swift type that the decoder uses. "" for a string.
	var invalidRawValue: Any {
		switch self {
		case .ENUM, .UINT8, .BYTE: UInt8.max
		case .UINT8Z: UInt8(0)
		case .SINT8: Int8.max
		case .SINT16: Int16.max
		case .UINT16: UInt16.max
		case .UINT16Z: UInt16(0)
		case .SINT32: Int32.max
		case .UINT32: UInt32.max
		case .UINT32Z: UInt32(0)
		case .SINT64: Int64.max
		case .UINT64: UInt64.max
		case .UINT64Z: UInt64(0)
		case .FLOAT32: Float32(bitPattern: 0xFFFF_FFFF)
		case .FLOAT64: Float64(bitPattern: 0xFFFF_FFFF_FFFF_FFFF)
		case .STRING: ""
		}
	}

	/// True when `value` is the invalid value of this base type.
	func isInvalidValue(_ value: Any) -> Bool {
		switch value {
		case let value as UInt8: self == .UINT8Z ? value == 0 : value == 0xFF
		case let value as Int8: value == 0x7F
		case let value as UInt16: self == .UINT16Z ? value == 0 : value == 0xFFFF
		case let value as Int16: value == 0x7FFF
		case let value as UInt32: self == .UINT32Z ? value == 0 : value == 0xFFFF_FFFF
		case let value as Int32: value == 0x7FFF_FFFF
		case let value as UInt64: self == .UINT64Z ? value == 0 : value == 0xFFFF_FFFF_FFFF_FFFF
		case let value as Int64: value == 0x7FFF_FFFF_FFFF_FFFF
		case let value as Float32: value.isNaN || value.bitPattern == 0xFFFF_FFFF
		case let value as Float64: value.isNaN || value.bitPattern == 0xFFFF_FFFF_FFFF_FFFF
		default: false
		}
	}
}
