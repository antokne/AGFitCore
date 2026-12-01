//
//  AGFitGarminRawBytes.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK

/// Makes the stored bytes of a field again from the raw values that the Garmin SDK decoded.
///
/// The SDK does not keep the bytes of a message. The timeline detail shows the bytes, as in
/// AGFitCore 1.x (FitDataProtocol), so this type makes them from the raw values, the size and the byte order.
enum AGFitGarminRawBytes {

	/// - Parameter field: The decoded field, or nil when the SDK removed it because all its values are invalid.
	static func data(of field: FieldBase?, size: Int, baseType: BaseType, bigEndian: Bool) -> Data {
		if baseType == .STRING {
			var bytes = Data()
			var index = 0
			while let text = field?.getRawValue(index: index) as? String {
				if index > 0 { bytes.append(0) }
				bytes.append(contentsOf: Array(text.utf8))
				index += 1
			}
			if bytes.count < size {
				bytes.append(contentsOf: [UInt8](repeating: 0, count: size - bytes.count))
			}
			return bytes.prefix(size)
		}
		let elementSize = Int(baseType.byteSize)
		let count = max(size / elementSize, 1)
		var bytes = Data()
		for index in 0..<count {
			var element = littleEndianBytes(field?.getRawValue(index: index), size: elementSize) ?? invalidBytes(baseType)
			if bigEndian {
				element.reverse()
			}
			bytes.append(contentsOf: element)
		}
		return bytes
	}

	/// The size of a field in bytes when the encoder writes it: the values, or the UTF-8 text with a 0 after each string.
	static func size(of field: Field) -> Int {
		let baseType = field.getBaseType()
		let count = field.count
		if baseType == .STRING {
			return (0..<count).reduce(0) { total, index in
				total + ((field.getRawValue(index: index) as? String)?.utf8.count ?? 0) + 1
			}
		}
		return max(count, 1) * Int(baseType.byteSize)
	}

	/// The invalid value of the base type, in little-endian order.
	///
	/// The decoder removes all values of a field when none of them is valid. The bytes are then the invalid values.
	static func invalidBytes(_ baseType: BaseType) -> [UInt8] {
		let size = Int(baseType.byteSize)
		switch baseType {
		case .UINT8Z, .UINT16Z, .UINT32Z, .UINT64Z, .STRING:
			return [UInt8](repeating: 0, count: size)
		case .SINT8, .SINT16, .SINT32, .SINT64:
			return [UInt8](repeating: 0xFF, count: size - 1) + [0x7F]
		default:
			return [UInt8](repeating: 0xFF, count: size)
		}
	}

	private static func littleEndianBytes(_ value: Any?, size: Int) -> [UInt8]? {
		let bits: UInt64
		switch value {
		case let value as UInt8: bits = UInt64(value)
		case let value as Int8: bits = UInt64(UInt8(bitPattern: value))
		case let value as UInt16: bits = UInt64(value)
		case let value as Int16: bits = UInt64(UInt16(bitPattern: value))
		case let value as UInt32: bits = UInt64(value)
		case let value as Int32: bits = UInt64(UInt32(bitPattern: value))
		case let value as UInt64: bits = value
		case let value as Int64: bits = UInt64(bitPattern: value)
		// The SDK stores an invalid float as NaN. The bit pattern of that NaN can be different from the FIT invalid value.
		case let value as Float32: guard value.isNaN == false else { return nil }; bits = UInt64(value.bitPattern)
		case let value as Float64: guard value.isNaN == false else { return nil }; bits = value.bitPattern
		default: return nil
		}
		return (0..<size).map { UInt8(truncatingIfNeeded: bits >> (8 * UInt64($0))) }
	}
}
