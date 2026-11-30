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
/// A fork message changes through the fork, and a Garmin message through `AGFitGarminMessage+Editing`.
/// Both messages of a copy must come from the same backend. Else nothing is copied.
extension AGFitMessage {

	/// Copies each field of `source` that is not in `excluding`. A copied field replaces the field in this message.
	///
	/// The copied values are the stored values of `source`. The function does not calculate them again.
	/// - Returns: The fields that the function copied.
	@discardableResult
	func copyFields(from source: AGFitMessage, excluding: Set<UInt8> = []) -> AGFitCopiedFields {
		if let garminMessage, let sourceMessage = source.garminMessage {
			guard garminMessage.globalNumber == sourceMessage.globalNumber else {
				return AGFitCopiedFields(fieldNumbers: [], developerFields: [])
			}
			return garminMessage.copyFields(from: sourceMessage, excluding: excluding)
		}
		guard let fitMessage, let sourceMessage = source.fitMessage else {
			return AGFitCopiedFields(fieldNumbers: [], developerFields: [])
		}
		return AGFitCopiedFields(fitMessage.copyFields(from: sourceMessage, excluding: excluding))
	}

	/// Removes the fields. A save does not write them.
	func removeFields(_ fieldNumbers: Set<UInt8>) {
		fitMessage?.removeFields(fieldNumbers)
		garminMessage?.removeFields(fieldNumbers)
	}
}

extension AGFitMessage {

	/// Adds a developer field value, encoded as `field` describes.
	///
	/// - Parameters:
	///   - value: A number, a string or an array, in the type of the field (for example `[Int16]` for `sint16` values).
	///   - field: The developer field description.
	/// - Returns: True when the value was added. Always false for a Garmin message: only a new recording
	///   adds developer data, and a new recording uses the fork until Phase 5 of the migration plan.
	@discardableResult
	func addDeveloperData(_ value: Any, field: AGFitFieldDescription) -> Bool {
		guard let fitMessage, let description = field.fieldDescription else { return false }
		return fitMessage.addDeveloperData(value: value, fieldDescription: description)
	}
}
