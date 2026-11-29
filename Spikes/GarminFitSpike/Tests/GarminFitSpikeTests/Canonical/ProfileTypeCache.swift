//
//  ProfileTypeCache.swift
//  GarminFitSpikeTests
//

import Foundation
import FITSwiftSDK

/// Keeps the profile base type of each field.
///
/// `Factory.createField` makes a full message for each call, so it is slow. The cache calls it once for each field.
final class ProfileTypeCache: @unchecked Sendable {
	// @unchecked Sendable: the lock protects `types`, the only mutable state.

	static let shared = ProfileTypeCache()

	private struct Key: Hashable {
		let messageNumber: UInt16
		let fieldNumber: UInt8
	}

	private let lock = NSLock()
	private var types: [Key: CanonicalElementType?] = [:]

	func type(messageNumber: UInt16, fieldNumber: UInt8) -> CanonicalElementType? {
		let key = Key(messageNumber: messageNumber, fieldNumber: fieldNumber)
		lock.lock()
		defer { lock.unlock() }
		if let cached = types[key] {
			return cached
		}
		let type = Factory.createField(mesgNum: messageNumber, fieldNum: fieldNumber).map { CanonicalElementType(baseType: $0.getBaseType()) }
		types[key] = type
		return type
	}
}
