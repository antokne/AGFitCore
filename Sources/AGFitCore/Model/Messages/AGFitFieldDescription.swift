//
//  AGFitFieldDescription.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK

/// A developer field description (message 206).
///
/// The reader does not put field descriptions in the message list. A writer needs them to write developer data.
public struct AGFitFieldDescription {
	/// The fork message, or nil when the Garmin backend decoded the field description.
	let fieldDescription: FieldDescriptionMessage?

	/// The Garmin message (206), or nil when the fork decoded the field description.
	let garminMessage: Mesg?

	init(_ fieldDescription: FieldDescriptionMessage) {
		self.fieldDescription = fieldDescription
		self.garminMessage = nil
	}

	init(garminMessage: Mesg) {
		self.fieldDescription = nil
		self.garminMessage = garminMessage
	}

	/// The developer field number.
	var definitionNumber: UInt8? {
		fieldDescription?.definitionNumber ?? garminMessage.flatMap { FieldDescriptionMesg(mesg: $0).getFieldDefinitionNumber() }
	}

	/// The global number of the message that has this developer field.
	var nativeMessageNumber: UInt16? {
		fieldDescription?.messageNumber ?? garminMessage.flatMap { FieldDescriptionMesg(mesg: $0).getNativeMesgNum()?.rawValue }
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
		self.init(FieldDescriptionMessage(dataIndex: developerDataIndex,
										  definitionNumber: fieldDefinitionNumber,
										  fieldName: name,
										  baseInfo: BaseTypeData(type: baseType.baseType),
										  units: units,
										  baseUnits: nil,
										  messageNumber: messageNumber,
										  fieldNumber: nil))
	}
}
