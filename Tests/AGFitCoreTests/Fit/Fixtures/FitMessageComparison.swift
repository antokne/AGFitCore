//
//  FitMessageComparison.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 28/11/26.
//

import Foundation
import FitDataProtocol

/// Compares two lists of FIT messages field by field, with the raw bytes.
///
/// The FIT encoder moves all developer data ID messages (207) and field description messages (206) to the start of the file.
/// Thus the comparison checks those messages without their position. It checks all other messages in order.
struct FitMessageComparison {

	/// One difference between the two lists.
	struct Difference: CustomStringConvertible {
		let index: Int
		let globalNumber: UInt16
		let detail: String

		var description: String {
			"message \(index) (\(globalNumber)): \(detail)"
		}
	}

	/// The message numbers that the comparison checks without their position.
	static let unorderedMessageNumbers: Set<UInt16> = [206, 207]

	/// Compares the messages.
	///
	/// - Parameters:
	///   - original: The messages of the original file.
	///   - other: The messages of the new file.
	///   - skippedMessageNumbers: Message numbers to leave out of the field comparison, for example rebuilt Lap and Session messages.
	///     The comparison still checks that these messages are at the same positions.
	/// - Returns: All differences. An empty list means that the lists are the same.
	static func differences(original: [FitMessage],
							other: [FitMessage],
							skippedMessageNumbers: Set<UInt16> = []) -> [Difference] {
		var differences: [Difference] = []

		let orderedOriginal = original.filter { unorderedMessageNumbers.contains($0.globalNumber) == false }
		let orderedOther = other.filter { unorderedMessageNumbers.contains($0.globalNumber) == false }

		if orderedOriginal.count != orderedOther.count {
			differences.append(Difference(index: -1, globalNumber: 0,
										  detail: "message count \(orderedOriginal.count) != \(orderedOther.count)"))
		}

		for (index, (lhs, rhs)) in zip(orderedOriginal, orderedOther).enumerated() {
			guard lhs.globalNumber == rhs.globalNumber else {
				differences.append(Difference(index: index, globalNumber: lhs.globalNumber,
											  detail: "message number \(lhs.globalNumber) != \(rhs.globalNumber)"))
				continue
			}
			guard skippedMessageNumbers.contains(lhs.globalNumber) == false else {
				continue
			}
			differences.append(contentsOf: fieldDifferences(lhs, rhs).map {
				Difference(index: index, globalNumber: lhs.globalNumber, detail: $0)
			})
		}

		for number in unorderedMessageNumbers {
			let lhs = original.filter { $0.globalNumber == number }.map(signature).sorted()
			let rhs = other.filter { $0.globalNumber == number }.map(signature).sorted()
			if lhs != rhs {
				differences.append(Difference(index: -1, globalNumber: number,
											  detail: "unordered messages differ: \(lhs.count) != \(rhs.count) or content changed"))
			}
		}

		return differences
	}

	/// The differences between the fields of two messages of the same type.
	static func fieldDifferences(_ lhs: FitMessage, _ rhs: FitMessage) -> [String] {
		var result: [String] = []
		if lhs.byteOrder != rhs.byteOrder {
			result.append("byte order \(lhs.byteOrder) != \(rhs.byteOrder)")
		}
		if lhs.fieldNumbers != rhs.fieldNumbers {
			result.append("fields \(lhs.fieldNumbers) != \(rhs.fieldNumbers)")
		}
		for field in Set(lhs.fieldNumbers).intersection(rhs.fieldNumbers).sorted() where lhs.rawData(for: field) != rhs.rawData(for: field) {
			result.append("field \(field) bytes \(hex(lhs.rawData(for: field))) != \(hex(rhs.rawData(for: field)))")
		}
		if lhs.developerFieldKeys != rhs.developerFieldKeys {
			result.append("developer fields \(lhs.developerFieldKeys.count) != \(rhs.developerFieldKeys.count)")
		}
		for key in lhs.developerFieldKeys where lhs.rawDeveloperData(for: key) != rhs.rawDeveloperData(for: key) {
			result.append("developer field \(key.dataIndex)/\(key.fieldNumber) bytes \(hex(lhs.rawDeveloperData(for: key))) != \(hex(rhs.rawDeveloperData(for: key)))")
		}
		return result
	}

	private static func signature(_ message: FitMessage) -> String {
		message.fieldNumbers.map { "\($0)=\(hex(message.rawData(for: $0)))" }.joined(separator: ",")
	}

	private static func hex(_ data: Data?) -> String {
		guard let data else { return "nil" }
		return data.map { String(format: "%02X", $0) }.joined()
	}
}
