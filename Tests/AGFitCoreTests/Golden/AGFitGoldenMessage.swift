//
//  AGFitGoldenMessage.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
@testable import AGFitCore

/// The text that the timeline shows for one message.
///
/// `summary` is made from `nameValues` (name, value and unit of each field, in order).
/// Thus `summary` also checks `nameValues`.
struct AGFitGoldenMessage: Codable, Equatable {
	var index: Int
	var number: UInt16
	var name: String
	var summary: String
	var devDataFields: String
	var isValid: Bool
	var invalidReason: String

	init(index: Int, message: AGFitMessage) {
		self.index = index
		number = message.globalNumber
		name = message.name
		summary = message.summary
		devDataFields = message.devDataFields
		isValid = message.isValid
		invalidReason = message.invalidReason
	}

	/// The text of each message, with its index.
	static func list(_ messages: [AGFitMessage]) -> [AGFitGoldenMessage] {
		messages.enumerated().map { AGFitGoldenMessage(index: $0.offset, message: $0.element) }
	}
}

/// A block of messages next to each other with the same global message number.
///
/// The list of runs gives the message order of a file in a short form.
struct AGFitGoldenMessageRun: Codable, Equatable {
	var number: UInt16
	var count: Int

	static func runs(_ messages: [AGFitMessage]) -> [AGFitGoldenMessageRun] {
		var runs: [AGFitGoldenMessageRun] = []
		for message in messages {
			if let last = runs.last, last.number == message.globalNumber {
				runs[runs.count - 1].count += 1
			} else {
				runs.append(AGFitGoldenMessageRun(number: message.globalNumber, count: 1))
			}
		}
		return runs
	}
}
