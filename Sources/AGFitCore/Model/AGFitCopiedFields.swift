//
//  AGFitCopiedFields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol

/// The fields that `AGFitMessage.copyFields(from:excluding:)` copied.
public struct AGFitCopiedFields: Equatable {
	/// The copied field numbers.
	public let fieldNumbers: [UInt8]
	/// The copied developer fields.
	public let developerFields: [AGFitDeveloperFieldKey]

	public var isEmpty: Bool {
		fieldNumbers.isEmpty && developerFields.isEmpty
	}

	init(fieldNumbers: [UInt8], developerFields: [AGFitDeveloperFieldKey]) {
		self.fieldNumbers = fieldNumbers
		self.developerFields = developerFields
	}

	init(_ copied: FitMessageCopiedFields) {
		fieldNumbers = copied.fieldNumbers
		developerFields = copied.developerFields.map { AGFitDeveloperFieldKey(dataIndex: $0.dataIndex, fieldNumber: $0.fieldNumber) }
	}
}

/// Identifies one developer field: the developer data index and the field number.
public struct AGFitDeveloperFieldKey: Hashable {
	public let dataIndex: UInt8
	public let fieldNumber: UInt8

	public init(dataIndex: UInt8, fieldNumber: UInt8) {
		self.dataIndex = dataIndex
		self.fieldNumber = fieldNumber
	}
}
