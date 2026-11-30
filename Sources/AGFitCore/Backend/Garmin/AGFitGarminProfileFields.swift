//
//  AGFitGarminProfileFields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK

/// The profile fields of each message type, for new fields.
///
/// `Factory.createField(mesgNum:fieldNum:)` makes the whole profile message for each field. For a Record,
/// that is about 100 fields and 0.17 ms for each Paused Record. This type makes each profile message one time
/// and gives a copy of the field.
enum AGFitGarminProfileFields {

	private static let lock = NSLock()

	// The lock guards all reads and writes. The templates are only read and copied.
	nonisolated(unsafe) private static var templates: [UInt16: Mesg] = [:]

	/// A new profile field with no values, or nil when the profile does not have the field.
	static func field(mesgNum: UInt16, fieldNum: UInt8) -> Field? {
		lock.lock()
		defer { lock.unlock() }
		let template: Mesg
		if let cached = templates[mesgNum] {
			template = cached
		} else {
			template = Factory.getMesg(mesgNum: mesgNum)
			templates[mesgNum] = template
		}
		return template.getField(fieldNum: fieldNum).map { Field(field: $0) }
	}
}
