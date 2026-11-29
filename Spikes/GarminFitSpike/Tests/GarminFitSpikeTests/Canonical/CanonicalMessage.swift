//
//  CanonicalMessage.swift
//  GarminFitSpikeTests
//

import Foundation

/// The key of one developer field: the developer data index and the field definition number.
struct CanonicalDeveloperKey: Hashable, Comparable, CustomStringConvertible {
	let dataIndex: UInt8
	let fieldNumber: UInt8

	static func < (lhs: CanonicalDeveloperKey, rhs: CanonicalDeveloperKey) -> Bool {
		(lhs.dataIndex, lhs.fieldNumber) < (rhs.dataIndex, rhs.fieldNumber)
	}

	var description: String { "\(dataIndex)/\(fieldNumber)" }
}

/// One FIT message in a form that does not depend on the library that decoded it.
///
/// Each field holds its stored bytes (before scale and offset), in little-endian order.
/// A field that holds only invalid values is not in the message.
/// String fields do not have trailing null bytes.
struct CanonicalMessage: Equatable, CustomStringConvertible {
	let messageNumber: UInt16
	var fields: [UInt8: [UInt8]] = [:]
	var developerFields: [CanonicalDeveloperKey: [UInt8]] = [:]

	init(messageNumber: UInt16) {
		self.messageNumber = messageNumber
	}

	/// A text that identifies the full content. Use it to compare messages without their position.
	var signature: String {
		let fieldText = fields.keys.sorted().map { "\($0)=\(Self.hex(fields[$0]!))" }
		let developerText = developerFields.keys.sorted().map { "d\($0)=\(Self.hex(developerFields[$0]!))" }
		return "\(messageNumber):" + (fieldText + developerText).joined(separator: ",")
	}

	var description: String { signature }

	static func hex(_ bytes: [UInt8]) -> String {
		bytes.map { byte in
			let text = String(byte, radix: 16, uppercase: true)
			return byte < 0x10 ? "0" + text : text
		}.joined()
	}
}

// MARK: - Builders for the expected messages

extension CanonicalMessage {

	mutating func set<T: FixedWidthInteger>(_ fieldNumber: UInt8, _ value: T?) {
		guard let value else { return }
		set(fieldNumber, bytes: CanonicalBytes.littleEndian(value), elementType: CanonicalElementType(integer: T.self))
	}

	mutating func set<T: FixedWidthInteger>(_ fieldNumber: UInt8, array: [T]?) {
		guard let array else { return }
		set(fieldNumber, bytes: array.flatMap { CanonicalBytes.littleEndian($0) }, elementType: CanonicalElementType(integer: T.self))
	}

	mutating func set(_ fieldNumber: UInt8, string: String?) {
		guard let string else { return }
		set(fieldNumber, bytes: Array(string.utf8), elementType: .string)
	}

	mutating func set(_ fieldNumber: UInt8, bytes: [UInt8], elementType: CanonicalElementType) {
		let normalized = elementType.normalized(bytes)
		guard elementType.isAllInvalid(normalized) == false else { return }
		fields[fieldNumber] = normalized
	}

	mutating func setDeveloper(_ key: CanonicalDeveloperKey, bytes: [UInt8], elementType: CanonicalElementType) {
		let normalized = elementType.normalized(bytes)
		guard elementType.isAllInvalid(normalized) == false else { return }
		developerFields[key] = normalized
	}
}

/// Helpers that make little-endian bytes.
enum CanonicalBytes {
	static func littleEndian<T: FixedWidthInteger>(_ value: T) -> [UInt8] {
		withUnsafeBytes(of: value.littleEndian) { Array($0) }
	}

	static func littleEndian(_ value: Float) -> [UInt8] {
		littleEndian(value.bitPattern)
	}

	static func littleEndian(_ value: Double) -> [UInt8] {
		littleEndian(value.bitPattern)
	}
}
