//
//  AGFitSummaryComparison.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 28/11/26.
//

import Foundation
import FitDataProtocol
@testable import AGFitCore

/// Compares rebuilt Lap, Session and Activity messages with the original messages, field by field.
///
/// Each field of an original summary message gets one status:
/// - matched: the rebuilt value is within the tolerance of the original value.
/// - known gap: the value does not match, and the field is in the known gaps list.
/// - unexpected gap: the value does not match, and the field is not in the known gaps list. The test fails.
/// - copied: the rebuilder copied the field from the original. The value is not recalculated.
struct AGFitSummaryComparison {

	static let summaryMessageNumbers: Set<UInt16> = [18, 19, 34]

	struct FieldResult: CustomStringConvertible {
		let messageNumber: UInt16
		let occurrence: Int
		let fieldNumber: UInt8
		let original: String
		let rebuilt: String

		var description: String {
			"\(Self.messageName(messageNumber))[\(occurrence)] field \(fieldNumber): original \(original), rebuilt \(rebuilt)"
		}

		static func messageName(_ number: UInt16) -> String {
			switch number {
			case 18: return "Session"
			case 19: return "Lap"
			case 34: return "Activity"
			default: return "\(number)"
			}
		}
	}

	private(set) var matched: [FieldResult] = []
	private(set) var knownGaps: [FieldResult] = []
	private(set) var unexpectedGaps: [FieldResult] = []
	private(set) var copied: [FieldResult] = []
	private(set) var resolvedKnownGaps: [FieldResult] = []

	init(original: [FitMessage], saved: [FitMessage], reports: [AGFitRebuiltMessageReport], knownGaps gapList: [UInt16: Set<UInt8>]) {
		let originalSummaries = Self.summaries(in: original)
		let savedSummaries = Self.summaries(in: saved)

		var occurrences: [UInt16: Int] = [:]
		for (reportIndex, report) in reports.enumerated() {
			let occurrence = occurrences[report.messageNumber, default: 0]
			occurrences[report.messageNumber] = occurrence + 1

			guard reportIndex < originalSummaries.count, reportIndex < savedSummaries.count else {
				unexpectedGaps.append(FieldResult(messageNumber: report.messageNumber, occurrence: occurrence,
												  fieldNumber: 0, original: "message", rebuilt: "missing"))
				continue
			}
			let lhs = originalSummaries[reportIndex]
			let rhs = savedSummaries[reportIndex]
			let copiedFields = Set(report.copiedFields.fieldNumbers)
			let gaps = gapList[report.messageNumber] ?? []

			for field in lhs.fieldNumbers {
				let result = FieldResult(messageNumber: report.messageNumber,
										 occurrence: occurrence,
										 fieldNumber: field,
										 original: Self.text(lhs, field),
										 rebuilt: Self.text(rhs, field))
				if copiedFields.contains(field) {
					copied.append(result)
				} else if Self.matches(lhs, rhs, field: field, messageNumber: report.messageNumber) {
					matched.append(result)
					if gaps.contains(field) {
						resolvedKnownGaps.append(result)
					}
				} else if gaps.contains(field) {
					knownGaps.append(result)
				} else {
					unexpectedGaps.append(result)
				}
			}
		}
	}

	/// A readable report with the three groups.
	var report: String {
		func lines(_ title: String, _ results: [FieldResult]) -> String {
			"\(title) (\(results.count)):\n" + results.map { "  " + $0.description }.joined(separator: "\n")
		}
		return [
			"=== Summary round-trip report ===",
			lines("MATCHED", matched),
			lines("KNOWN GAP", knownGaps),
			lines("UNEXPECTED GAP", unexpectedGaps),
			lines("COPIED (not recalculated)", copied),
		].joined(separator: "\n")
	}

	// MARK: - Helpers

	private static func summaries(in messages: [FitMessage]) -> [FitMessage] {
		messages.filter { summaryMessageNumbers.contains($0.globalNumber) }
	}

	private static func matches(_ lhs: FitMessage, _ rhs: FitMessage, field: UInt8, messageNumber: UInt16) -> Bool {
		if let left = lhs.rawNumericValue(for: field), let right = rhs.rawNumericValue(for: field) {
			return abs(left - right) <= tolerance(messageNumber: messageNumber, field: field, original: left)
		}
		return lhs.rawData(for: field) == rhs.rawData(for: field)
	}

	/// The tolerance in raw units (before scale) for one field.
	private static func tolerance(messageNumber: UInt16, field: UInt8, original: Double) -> Double {
		let relative = abs(original) * 0.01
		switch (messageNumber, field) {
		case (18, 7), (18, 8), (19, 7), (19, 8), (34, 0):
			return 1_000 // time in ms: ±1 s
		case (18, 9), (19, 9):
			return 100 // distance in cm: ±1 m
		case (_, 253), (_, 2), (34, 5):
			return 1 // timestamps in s
		default:
			return max(1, relative) // ±1 %, at least 1 raw unit
		}
	}

	private static func text(_ message: FitMessage, _ field: UInt8) -> String {
		if let value = message.rawNumericValue(for: field) {
			return value == value.rounded() ? String(Int64(value)) : String(value)
		}
		guard let data = message.rawData(for: field) else { return "nil" }
		return "0x" + data.map { String(format: "%02X", $0) }.joined()
	}
}
