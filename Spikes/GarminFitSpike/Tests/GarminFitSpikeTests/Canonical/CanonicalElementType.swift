//
//  CanonicalElementType.swift
//  GarminFitSpikeTests
//

import Foundation
import FITSwiftSDK

/// The FIT base type of one field element, as the canonical form needs it.
///
/// The canonical form uses this type to find invalid values and to change the byte order.
enum CanonicalElementType: Equatable {
	case unsigned(size: Int)
	case signed(size: Int)
	case unsignedZ(size: Int)
	case float(size: Int)
	case string
	/// A type that the comparison does not know. All bytes 0xFF is the invalid value.
	case bytes

	init(integer type: (some FixedWidthInteger).Type) {
		let size = type.bitWidth / 8
		self = type.isSigned ? .signed(size: size) : .unsigned(size: size)
	}

	/// Makes the type from a Garmin SDK base type.
	init(baseType: BaseType) {
		switch baseType {
		case .ENUM, .UINT8: self = .unsigned(size: 1)
		case .BYTE: self = .bytes
		case .SINT8: self = .signed(size: 1)
		case .UINT16: self = .unsigned(size: 2)
		case .SINT16: self = .signed(size: 2)
		case .UINT32: self = .unsigned(size: 4)
		case .SINT32: self = .signed(size: 4)
		case .UINT64: self = .unsigned(size: 8)
		case .SINT64: self = .signed(size: 8)
		case .UINT8Z: self = .unsignedZ(size: 1)
		case .UINT16Z: self = .unsignedZ(size: 2)
		case .UINT32Z: self = .unsignedZ(size: 4)
		case .UINT64Z: self = .unsignedZ(size: 8)
		case .FLOAT32: self = .float(size: 4)
		case .FLOAT64: self = .float(size: 8)
		case .STRING: self = .string
		}
	}

	/// The type of a profile field. Message 65280 (Paused Record) uses the Record (20) profile.
	static func profile(messageNumber: UInt16, fieldNumber: UInt8) -> CanonicalElementType? {
		let profileMessage = messageNumber == 65280 ? 20 : messageNumber
		return ProfileTypeCache.shared.type(messageNumber: profileMessage, fieldNumber: fieldNumber)
	}

	var size: Int {
		switch self {
		case .unsigned(let size), .signed(let size), .unsignedZ(let size), .float(let size): size
		case .string, .bytes: 1
		}
	}

	/// The bytes of the invalid value of one element.
	var invalidElement: [UInt8] {
		switch self {
		case .unsigned(let size), .float(let size): Array(repeating: 0xFF, count: size)
		case .signed(let size): Array(repeating: 0xFF, count: size - 1) + [0x7F]
		case .unsignedZ(let size): Array(repeating: 0x00, count: size)
		case .string: []
		case .bytes: [0xFF]
		}
	}

	/// Removes the trailing null bytes of a string. Other types do not change.
	func normalized(_ bytes: [UInt8]) -> [UInt8] {
		guard self == .string else { return bytes }
		var result = bytes
		while result.last == 0 {
			result.removeLast()
		}
		return result
	}

	/// True if the field has no bytes, or if each element is the invalid value.
	func isAllInvalid(_ bytes: [UInt8]) -> Bool {
		if bytes.isEmpty { return true }
		switch self {
		case .string:
			return false
		case .bytes:
			return bytes.allSatisfy { $0 == 0xFF }
		case .float(let size):
			guard bytes.count % size == 0 else { return false }
			return stride(from: 0, to: bytes.count, by: size).allSatisfy { start in
				let element = Array(bytes[start..<start + size])
				if element.allSatisfy({ $0 == 0xFF }) { return true }
				return size == 4 ? Float(bitPattern: Self.uint32(element)).isNaN : Double(bitPattern: Self.uint64(element)).isNaN
			}
		default:
			guard bytes.count % size == 0 else { return false }
			let invalid = invalidElement
			return stride(from: 0, to: bytes.count, by: size).allSatisfy { Array(bytes[$0..<$0 + size]) == invalid }
		}
	}

	/// Reads the elements as signed numbers. Use it to find a difference of one step.
	func integers(_ bytes: [UInt8]) -> [Int64]? {
		switch self {
		case .unsigned(let size), .unsignedZ(let size):
			guard size < 8, bytes.count % size == 0 else { return nil }
			return stride(from: 0, to: bytes.count, by: size).map { Int64(Self.uint64(Array(bytes[$0..<$0 + size]))) }
		case .signed(let size):
			guard bytes.count % size == 0 else { return nil }
			return stride(from: 0, to: bytes.count, by: size).map {
				let raw = Self.uint64(Array(bytes[$0..<$0 + size]))
				let shift = UInt64(64 - size * 8)
				return Int64(bitPattern: raw << shift) >> Int64(shift)
			}
		default:
			return nil
		}
	}

	static func uint32(_ bytes: [UInt8]) -> UInt32 {
		UInt32(truncatingIfNeeded: uint64(bytes))
	}

	static func uint64(_ bytes: [UInt8]) -> UInt64 {
		bytes.enumerated().reduce(UInt64(0)) { $0 | (UInt64($1.element) << (8 * UInt64($1.offset))) }
	}
}
