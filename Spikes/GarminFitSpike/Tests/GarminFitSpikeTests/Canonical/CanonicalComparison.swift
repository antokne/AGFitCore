//
//  CanonicalComparison.swift
//  GarminFitSpikeTests
//

import Foundation

/// One difference between two lists of canonical messages.
struct CanonicalDifference: CustomStringConvertible {
	enum Kind: String {
		case messageCount = "message count"
		case messageNumber = "message number"
		case missingField = "missing field"
		case extraField = "extra field"
		case valueOneStep = "value differs by one step"
		case equivalentField = "same value in the enhanced field"
		case value = "value"
		case missingDeveloperField = "missing developer field"
		case extraDeveloperField = "extra developer field"
		case developerValue = "developer value"
		case unorderedMessages = "unordered messages"
	}

	let index: Int
	let messageNumber: UInt16
	let kind: Kind
	let field: String
	let detail: String
	/// The reason why the difference is permitted. Nil if it is not permitted.
	var permittedReason: String?

	var description: String {
		let prefix = permittedReason == nil ? "FAIL" : "ok  "
		let reason = permittedReason.map { " [permitted: \($0)]" } ?? ""
		return "\(prefix) #\(index) msg \(messageNumber) \(kind.rawValue) \(field): \(detail)\(reason)"
	}
}

/// The differences that the spike permits. See "Permitted differences" in the migration plan.
struct CanonicalPermissions {

	struct FieldRule {
		let messageNumbers: Set<UInt16>
		let fieldNumbers: Set<UInt8>
		let kinds: Set<CanonicalDifference.Kind>
		let reason: String
	}

	/// Two fields that hold the same value with a different size, for example `speed` (6) and `enhanced_speed` (73).
	struct EquivalentFields {
		let messageNumbers: Set<UInt16>
		let standard: UInt8
		let enhanced: UInt8
		let reason: String
	}

	struct DeveloperRule {
		let messageNumbers: Set<UInt16>
		let keys: Set<CanonicalDeveloperKey>
		let kinds: Set<CanonicalDifference.Kind>
		let reason: String
	}

	var fieldRules: [FieldRule] = []
	var developerRules: [DeveloperRule] = []
	var equivalentFields: [EquivalentFields] = []
	/// When true, a difference of one step of the scale is permitted (rounding).
	var permitsOneStep = true

	func reason(for difference: CanonicalDifference, fieldNumber: UInt8?, developerKey: CanonicalDeveloperKey? = nil) -> String? {
		if difference.kind == .valueOneStep, permitsOneStep {
			return "rounding, one scale step"
		}
		if let developerKey {
			return developerRules.first {
				$0.messageNumbers.contains(difference.messageNumber)
					&& $0.keys.contains(developerKey)
					&& $0.kinds.contains(difference.kind)
			}?.reason
		}
		guard let fieldNumber else { return nil }
		return fieldRules.first {
			$0.messageNumbers.contains(difference.messageNumber)
				&& $0.fieldNumbers.contains(fieldNumber)
				&& $0.kinds.contains(difference.kind)
		}?.reason
	}

	static let none = CanonicalPermissions(fieldRules: [], developerRules: [], equivalentFields: [], permitsOneStep: false)
}

enum CanonicalComparison {

	/// Messages that the fork encoder moves to the start of the file. The comparison checks them without their position.
	static let unorderedMessageNumbers: Set<UInt16> = [206, 207]

	/// Compares a result with the expected messages.
	static func differences(expected: [CanonicalMessage],
							actual: [CanonicalMessage],
							permissions: CanonicalPermissions) -> [CanonicalDifference] {
		var result: [CanonicalDifference] = []

		let orderedExpected = expected.filter { unorderedMessageNumbers.contains($0.messageNumber) == false }
		let orderedActual = actual.filter { unorderedMessageNumbers.contains($0.messageNumber) == false }

		if orderedExpected.count != orderedActual.count {
			result.append(CanonicalDifference(index: -1, messageNumber: 0, kind: .messageCount, field: "",
											  detail: "\(orderedExpected.count) expected, \(orderedActual.count) actual"))
		}

		for (index, (lhs, rhs)) in zip(orderedExpected, orderedActual).enumerated() {
			guard lhs.messageNumber == rhs.messageNumber else {
				result.append(CanonicalDifference(index: index, messageNumber: lhs.messageNumber, kind: .messageNumber, field: "",
												  detail: "\(lhs.messageNumber) expected, \(rhs.messageNumber) actual"))
				continue
			}
			result.append(contentsOf: fieldDifferences(index: index, expected: lhs, actual: rhs, permissions: permissions))
		}

		// Messages without a position: pair them by their key fields, then compare the fields.
		for number in unorderedMessageNumbers.sorted() {
			let lhs = Dictionary(grouping: expected.filter { $0.messageNumber == number }, by: unorderedKey)
			let rhs = Dictionary(grouping: actual.filter { $0.messageNumber == number }, by: unorderedKey)
			for key in Set(lhs.keys).union(rhs.keys).sorted() {
				guard let left = lhs[key]?.first, let right = rhs[key]?.first, lhs[key]?.count == rhs[key]?.count else {
					result.append(CanonicalDifference(index: -1, messageNumber: number, kind: .unorderedMessages, field: key,
													  detail: "\(lhs[key]?.count ?? 0) expected, \(rhs[key]?.count ?? 0) actual"))
					continue
				}
				result.append(contentsOf: fieldDifferences(index: -1, expected: left, actual: right, permissions: permissions))
			}
		}
		return result
	}

	/// The key of a message without a position: the developer data index (207), or the index and field number (206).
	static func unorderedKey(_ message: CanonicalMessage) -> String {
		switch message.messageNumber {
		case 206: "\(message.fields[0].map(CanonicalMessage.hex) ?? "-")/\(message.fields[1].map(CanonicalMessage.hex) ?? "-")"
		case 207: message.fields[3].map(CanonicalMessage.hex) ?? "-"
		default: message.signature
		}
	}

	static func fieldDifferences(index: Int,
								 expected: CanonicalMessage,
								 actual: CanonicalMessage,
								 permissions: CanonicalPermissions) -> [CanonicalDifference] {
		var result: [CanonicalDifference] = []
		let number = expected.messageNumber

		func add(_ kind: CanonicalDifference.Kind, _ field: UInt8?, _ fieldText: String, _ detail: String, developerKey: CanonicalDeveloperKey? = nil) {
			var difference = CanonicalDifference(index: index, messageNumber: number, kind: kind, field: fieldText, detail: detail)
			difference.permittedReason = permissions.reason(for: difference, fieldNumber: field, developerKey: developerKey)
			result.append(difference)
		}

		// Equivalent fields: the same value in the standard field on one side and in the enhanced field on the other side.
		var matchedFields: Set<UInt8> = []
		for rule in permissions.equivalentFields where rule.messageNumbers.contains(number) {
			for (lhs, rhs) in [(expected, actual), (actual, expected)] {
				guard let standard = lhs.fields[rule.standard], lhs.fields[rule.enhanced] == nil,
					  let enhanced = rhs.fields[rule.enhanced], rhs.fields[rule.standard] == nil,
					  matchedFields.isDisjoint(with: [rule.standard, rule.enhanced]) else { continue }
				let standardValue = CanonicalElementType.profile(messageNumber: number, fieldNumber: rule.standard)?.integers(standard)
				let enhancedValue = CanonicalElementType.profile(messageNumber: number, fieldNumber: rule.enhanced)?.integers(enhanced)
				let isEqual = standardValue == enhancedValue
				let isOneStep = permissions.permitsOneStep && standardValue != nil && enhancedValue != nil
					&& standardValue!.count == enhancedValue!.count
					&& zip(standardValue!, enhancedValue!).allSatisfy { abs($0 - $1) <= 1 }
				let kind: CanonicalDifference.Kind = isEqual || isOneStep ? .equivalentField : .value
				var difference = CanonicalDifference(index: index, messageNumber: number, kind: kind,
													 field: "\(rule.standard)/\(rule.enhanced)\(isEqual ? "" : " (one step)")",
													 detail: "\(CanonicalMessage.hex(standard)) in \(rule.standard), \(CanonicalMessage.hex(enhanced)) in \(rule.enhanced)")
				difference.permittedReason = isEqual ? rule.reason : (isOneStep ? rule.reason + ", and rounding, one scale step" : nil)
				result.append(difference)
				matchedFields.formUnion([rule.standard, rule.enhanced])
			}
		}

		for field in Set(expected.fields.keys).union(actual.fields.keys).subtracting(matchedFields).sorted() {
			switch (expected.fields[field], actual.fields[field]) {
			case (let lhs?, nil):
				add(.missingField, field, "\(field)", CanonicalMessage.hex(lhs))
			case (nil, let rhs?):
				add(.extraField, field, "\(field)", CanonicalMessage.hex(rhs))
			case (let lhs?, let rhs?) where lhs != rhs:
				let kind: CanonicalDifference.Kind = isOneStep(lhs, rhs, messageNumber: number, fieldNumber: field) ? .valueOneStep : .value
				add(kind, field, "\(field)", "\(CanonicalMessage.hex(lhs)) expected, \(CanonicalMessage.hex(rhs)) actual")
			default:
				break
			}
		}

		for key in Set(expected.developerFields.keys).union(actual.developerFields.keys).sorted() {
			switch (expected.developerFields[key], actual.developerFields[key]) {
			case (let lhs?, nil):
				add(.missingDeveloperField, nil, "dev \(key)", CanonicalMessage.hex(lhs), developerKey: key)
			case (nil, let rhs?):
				add(.extraDeveloperField, nil, "dev \(key)", CanonicalMessage.hex(rhs), developerKey: key)
			case (let lhs?, let rhs?) where lhs != rhs:
				add(.developerValue, nil, "dev \(key)", "\(CanonicalMessage.hex(lhs)) expected, \(CanonicalMessage.hex(rhs)) actual", developerKey: key)
			default:
				break
			}
		}
		return result
	}

	private static func isOneStep(_ lhs: [UInt8], _ rhs: [UInt8], messageNumber: UInt16, fieldNumber: UInt8) -> Bool {
		guard let type = CanonicalElementType.profile(messageNumber: messageNumber, fieldNumber: fieldNumber),
			  let left = type.integers(lhs), let right = type.integers(rhs), left.count == right.count else {
			return false
		}
		return zip(left, right).allSatisfy { abs($0 - $1) <= 1 }
	}
}

/// A text report of one comparison.
struct CanonicalReport {
	let title: String
	let expected: [CanonicalMessage]
	let actual: [CanonicalMessage]
	let differences: [CanonicalDifference]

	var failures: [CanonicalDifference] { differences.filter { $0.permittedReason == nil } }

	var text: String {
		var lines = ["## \(title)", ""]
		let numbers = Set(expected.map(\.messageNumber)).union(actual.map(\.messageNumber)).sorted()
		lines.append("| msg | expected | actual | failures | permitted |")
		lines.append("|---|---|---|---|---|")
		for number in numbers {
			let failed = differences.filter { $0.messageNumber == number && $0.permittedReason == nil }.count
			let permitted = differences.filter { $0.messageNumber == number && $0.permittedReason != nil }.count
			lines.append("| \(number) | \(expected.filter { $0.messageNumber == number }.count) | \(actual.filter { $0.messageNumber == number }.count) | \(failed) | \(permitted) |")
		}
		lines.append("")
		lines.append("Summary of differences (kind, message, field: count):")
		var groups: [String: (count: Int, sample: CanonicalDifference)] = [:]
		for difference in differences {
			let key = "\(difference.permittedReason == nil ? "FAIL" : "ok  ") \(difference.kind.rawValue), msg \(difference.messageNumber), field \(difference.field)"
			groups[key] = (count: (groups[key]?.count ?? 0) + 1, sample: groups[key]?.sample ?? difference)
		}
		for key in groups.keys.sorted() {
			let group = groups[key]!
			lines.append("- \(key): \(group.count)x. First: \(group.sample)")
		}
		if differences.isEmpty {
			lines.append("- none")
		}
		lines.append("")
		return lines.joined(separator: "\n")
	}
}
