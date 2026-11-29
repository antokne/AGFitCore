//
//  AGFitDeveloperValue.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation

/// One decoded developer field value of a message.
public struct AGFitDeveloperValue {
	/// The field name from the field description, if any.
	public let fieldName: String?
	/// The units from the field description, if any.
	public let units: String?
	/// The decoded value: a number, a string, or an array.
	public let value: Any?

	public init(fieldName: String?, units: String?, value: Any?) {
		self.fieldName = fieldName
		self.units = units
		self.value = value
	}
}
