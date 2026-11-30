//
//  AGFitMessage+Editing.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol

/// Field-level changes to a message. The Paused Record converter and the summary rebuilder use them.
///
/// Only a fork message can change. For a Garmin message, these functions do nothing (migration plan, Phase 4).
extension AGFitMessage {

	/// Copies each field of `source` that is not in `excluding`. A copied field replaces the field in this message.
	///
	/// The copied values are the stored values of `source`. The function does not calculate them again.
	/// - Returns: The fields that the function copied.
	@discardableResult
	func copyFields(from source: AGFitMessage, excluding: Set<UInt8> = []) -> AGFitCopiedFields {
		guard let fitMessage, let sourceMessage = source.fitMessage else {
			return AGFitCopiedFields(fieldNumbers: [], developerFields: [])
		}
		return AGFitCopiedFields(fitMessage.copyFields(from: sourceMessage, excluding: excluding))
	}

	/// Removes the fields. A save does not write them.
	func removeFields(_ fieldNumbers: Set<UInt8>) {
		fitMessage?.removeFields(fieldNumbers)
	}
}

extension AGFitMessage {

	/// Adds a developer field value, encoded as `field` describes.
	///
	/// - Parameters:
	///   - value: A number, a string or an array, in the type of the field (for example `[Int16]` for `sint16` values).
	///   - field: The developer field description.
	/// - Returns: True when the value was added.
	@discardableResult
	func addDeveloperData(_ value: Any, field: AGFitFieldDescription) -> Bool {
		fitMessage?.addDeveloperData(value: value, fieldDescription: field.fieldDescription) ?? false
	}
}
