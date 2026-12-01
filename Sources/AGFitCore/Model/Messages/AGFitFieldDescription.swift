//
//  AGFitFieldDescription.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK

/// A developer field description (message 206).
///
/// The reader does not put field descriptions in the message list. A writer needs them to write developer data.
public struct AGFitFieldDescription {

	/// The Garmin message (206).
	let garminMessage: Mesg

	init(garminMessage: Mesg) {
		self.garminMessage = garminMessage
	}

	/// The developer data index.
	var developerDataIndex: UInt8? {
		FieldDescriptionMesg(mesg: garminMessage).getDeveloperDataIndex()
	}

	/// The developer field number.
	var definitionNumber: UInt8? {
		FieldDescriptionMesg(mesg: garminMessage).getFieldDefinitionNumber()
	}

	/// The global number of the message that has this developer field.
	var nativeMessageNumber: UInt16? {
		garminMessage.getField(fieldNum: FieldDescriptionMesg.nativeMesgNumFieldNum)?.getValue(index: 0)
			.flatMap(AGFitGarminValue.double)
			.map { UInt16($0) }
	}
}

extension Array where Element == AGFitFieldDescription {
	/// The descriptions of the developer fields of one message type.
	func fields(for messageNumber: UInt16) -> [AGFitFieldDescription] {
		filter { ($0.nativeMessageNumber ?? 0) == messageNumber }
	}
}

extension AGFitFieldDescription {

	/// Makes a new developer field description.
	///
	/// - Parameters:
	///   - name: The field name.
	///   - developerDataIndex: The index of the developer data ID message.
	///   - fieldDefinitionNumber: The developer field number.
	///   - messageNumber: The global number of the message that has the field.
	///   - units: The units text.
	///   - baseType: The base type of the stored value.
	init(name: String,
		 developerDataIndex: UInt8,
		 fieldDefinitionNumber: UInt8,
		 messageNumber: UInt16? = nil,
		 units: String? = nil,
		 baseType: AGFitBaseType) {
		let description = FieldDescriptionMesg()
		try? description.setDeveloperDataIndex(developerDataIndex)
		try? description.setFieldDefinitionNumber(fieldDefinitionNumber)
		try? description.setFitBaseTypeId(baseType.fitBaseType)
		try? description.setFieldName(index: 0, value: name)
		if let units {
			try? description.setUnits(index: 0, value: units)
		}
		if let messageNumber {
			try? description.setFieldValue(fieldNum: FieldDescriptionMesg.nativeMesgNumFieldNum, value: messageNumber)
		}
		self.init(garminMessage: description)
	}
}

private extension AGFitBaseType {
	/// The FIT `fit_base_type` value, with the endian bit for multi-byte types.
	var fitBaseType: FitBaseType {
		switch self {
		case .enumType: .enum
		case .sint8: .sint8
		case .uint8: .uint8
		case .sint16: .sint16
		case .uint16: .uint16
		case .sint32: .sint32
		case .uint32: .uint32
		case .string: .string
		case .float32: .float32
		case .float64: .float64
		}
	}
}
