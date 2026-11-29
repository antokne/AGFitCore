//
//  AGFitGoldenJSON.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation

/// Writes and compares golden snapshot JSON.
///
/// A snapshot file has one top-level key on each line, and one array item on each line.
/// Thus a `git diff` of a snapshot shows the changed messages or samples.
struct AGFitGoldenJSON {

	private var parts: [String] = []

	private static let encoder: JSONEncoder = {
		let encoder = JSONEncoder()
		encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
		return encoder
	}()

	static func compact<T: Encodable>(_ value: T) throws -> String {
		String(bytes: try encoder.encode(value), encoding: .utf8) ?? ""
	}

	/// Adds a key with its value on one line.
	mutating func add<T: Encodable>(_ key: String, _ value: T) throws {
		parts.append("\"\(key)\": " + (try Self.compact(value)))
	}

	/// Adds a key with an array. Each item is on its own line.
	mutating func addLines<T: Encodable>(_ key: String, _ items: [T]) throws {
		if items.isEmpty {
			parts.append("\"\(key)\": []")
			return
		}
		let lines = try items.map { "  " + (try Self.compact($0)) }
		parts.append("\"\(key)\": [\n" + lines.joined(separator: ",\n") + "\n]")
	}

	var text: String {
		"{\n" + parts.joined(separator: ",\n") + "\n}\n"
	}

	// MARK: - Compare

	/// Compares two lists item by item. Returns one line for each different item.
	static func differences<T: Encodable & Equatable>(_ label: String, expected: [T], actual: [T]) -> [String] {
		var result: [String] = []
		if expected.count != actual.count {
			result.append("\(label): count \(expected.count) → \(actual.count)")
		}
		for index in 0..<min(expected.count, actual.count) where expected[index] != actual[index] {
			let old = (try? compact(expected[index])) ?? "?"
			let new = (try? compact(actual[index])) ?? "?"
			result.append("\(label)[\(index)]:\n  expected \(old)\n  actual   \(new)")
		}
		return result
	}

	/// Compares two values. Returns one line when they are different.
	static func differences<T: Encodable & Equatable>(_ label: String, expected: T, actual: T) -> [String] {
		guard expected != actual else { return [] }
		let old = (try? compact(expected)) ?? "?"
		let new = (try? compact(actual)) ?? "?"
		return ["\(label):\n  expected \(old)\n  actual   \(new)"]
	}
}
