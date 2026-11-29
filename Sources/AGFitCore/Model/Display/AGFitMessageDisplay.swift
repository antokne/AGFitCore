//
//  AGFitMessageDisplay.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import AGCore

/// The text and the validation of one message type. Each typed message with message text conforms.
protocol AGFitMessageDisplay {
	/// The display name of the message type, for example "Record".
	var messageName: String { get }
	/// The name, value and unit of each field, in display order.
	var nameValues: [NameValueUnitType] { get }
	/// True when the message has the fields that it must have.
	func specificMessageIsValid() -> Bool
	/// Why the message is not valid. Empty for a valid message.
	var specificInvalidReason: String { get }
}

extension AGFitMessageDisplay {
	var formatter: AGFormatter {
		AGFormatter.sharedFormatter
	}
}
