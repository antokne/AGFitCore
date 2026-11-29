//
//  FileTypeHints.swift
//  GarminFitSpikeTests
//

import Foundation
import FITSwiftSDK

/// The base type of each field, as the definition messages of one file give it.
///
/// The fork does not give the base type of a raw field. The canonical form of a fork message needs it
/// to change big-endian bytes, to find invalid values and to find strings. The hints come from the
/// definition messages only (the file structure), not from the decoded values.
struct FileTypeHints {
	var fields: [UInt16: [UInt8: CanonicalElementType]] = [:]

	func type(messageNumber: UInt16, fieldNumber: UInt8) -> CanonicalElementType? {
		fields[messageNumber]?[fieldNumber]
	}

	/// Reads the definition messages of the data with the Garmin decoder.
	static func read(_ data: Data) -> FileTypeHints {
		let collector = Collector()
		let decoder = Decoder(stream: FITSwiftSDK.InputStream(data: data))
		decoder.addMesgDefinitionListener(collector)
		try? decoder.read()
		return collector.hints
	}

	/// Changes a fork base type number (without the endian bit) to a canonical type.
	static func elementType(forkBaseType raw: UInt8) -> CanonicalElementType? {
		guard let baseType = BaseType(rawValue: raw) ?? BaseType(rawValue: raw | 0x80) else { return nil }
		return CanonicalElementType(baseType: baseType)
	}

	private final class Collector: MesgDefinitionListener {
		var hints = FileTypeHints()

		func onMesgDefinition(_ mesgDefinition: MesgDefinition) throws {
			for field in mesgDefinition.fieldDefinitions {
				hints.fields[mesgDefinition.globalMessageNumber, default: [:]][field.num] = CanonicalElementType(baseType: field.baseType)
			}
		}
	}
}
