//
//  AGFitMessage+Editing.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation

/// Field-level changes to a message. The Paused Record converter, the summary rebuilder and new recordings use them.
///
/// The changes are in the Garmin message (`AGFitGarminMessage+Editing`).
extension AGFitMessage {

	/// Copies each field of `source` that is not in `excluding`. A copied field replaces the field in this message.
	///
	/// The copied values are the stored values of `source`. The function does not calculate them again.
	/// Nothing is copied when the two messages have different global message numbers.
	/// - Returns: The fields that the function copied.
	@discardableResult
	func copyFields(from source: AGFitMessage, excluding: Set<UInt8> = []) -> AGFitCopiedFields {
		guard garminMessage.globalNumber == source.garminMessage.globalNumber else {
			return AGFitCopiedFields(fieldNumbers: [], developerFields: [])
		}
		return garminMessage.copyFields(from: source.garminMessage, excluding: excluding)
	}

	/// Removes the fields. A save does not write them.
	func removeFields(_ fieldNumbers: Set<UInt8>) {
		garminMessage.removeFields(fieldNumbers)
	}

	/// Adds a developer field value, encoded as `field` describes.
	///
	/// - Parameters:
	///   - value: A number, a string or an array, in the type of the field (for example `[Int16]` for `sint16` values).
	///   - field: The developer field description.
	/// - Returns: True when the value was added.
	@discardableResult
	func addDeveloperData(_ value: Any, field: AGFitFieldDescription) -> Bool {
		garminMessage.addDeveloperData(value, description: field.garminMessage)
	}
}
