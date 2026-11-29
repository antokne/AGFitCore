//
//  AGFitGoldenConversionSnapshot.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
@testable import AGFitCore

/// The golden snapshot of one Paused Record conversion, after the summary rebuild.
///
/// It has the conversion numbers, the messages near the converted run, and all Lap, Session and Activity messages.
/// The other messages do not change in a conversion. `AGFitPausedRecordConverterTests` checks that.
struct AGFitGoldenConversionSnapshot: AGFitGoldenSnapshotProtocol {

	/// The number of messages before and after the converted run that the snapshot keeps.
	static let margin = 3

	var environment: AGFitGoldenEnvironment
	var convertedCount: Int
	var addedDistance: Double
	var removedEventCount: Int
	var addedEventCount: Int
	var messageCount: Int
	var messageCounts: [String: Int]
	/// The converted run and `margin` messages on each side.
	var window: [AGFitGoldenMessage]
	/// All Lap (19), Session (18) and Activity (34) messages.
	var summaryMessages: [AGFitGoldenMessage]

	/// - Parameters:
	///   - conversion: The converter result.
	///   - messages: The messages after the summary rebuild.
	///   - selection: The selected rows, as indices of the messages before the conversion.
	init(conversion: AGFitPausedRecordConversion, messages: [FitMessage], selection: IndexSet) {
		environment = .current
		convertedCount = conversion.convertedCount
		addedDistance = (conversion.addedDistance * 1000).rounded() / 1000
		removedEventCount = conversion.removedEventCount
		addedEventCount = conversion.addedEventCount
		messageCount = messages.count

		var counts: [String: Int] = [:]
		for message in messages {
			counts[String(message.messageType), default: 0] += 1
		}
		messageCounts = counts

		let first = max(0, (selection.first ?? 0) - Self.margin)
		let change = conversion.addedEventCount - conversion.removedEventCount
		let last = min(messages.count - 1, (selection.last ?? 0) + change + Self.margin)
		window = first <= last ? (first...last).map { AGFitGoldenMessage(index: $0, message: messages[$0]) } : []

		summaryMessages = messages.enumerated()
			.filter { [18, 19, 34].contains($0.element.messageType) }
			.map { AGFitGoldenMessage(index: $0.offset, message: $0.element) }
	}

	func jsonText() throws -> String {
		var json = AGFitGoldenJSON()
		try json.add("environment", environment)
		try json.add("convertedCount", convertedCount)
		try json.add("addedDistance", addedDistance)
		try json.add("removedEventCount", removedEventCount)
		try json.add("addedEventCount", addedEventCount)
		try json.add("messageCount", messageCount)
		try json.add("messageCounts", messageCounts)
		try json.addLines("summaryMessages", summaryMessages)
		try json.addLines("window", window)
		return json.text
	}

	func differences(from expected: AGFitGoldenConversionSnapshot) -> [String] {
		AGFitGoldenJSON.differences("convertedCount", expected: expected.convertedCount, actual: convertedCount)
			+ AGFitGoldenJSON.differences("addedDistance", expected: expected.addedDistance, actual: addedDistance)
			+ AGFitGoldenJSON.differences("removedEventCount", expected: expected.removedEventCount, actual: removedEventCount)
			+ AGFitGoldenJSON.differences("addedEventCount", expected: expected.addedEventCount, actual: addedEventCount)
			+ AGFitGoldenJSON.differences("messageCount", expected: expected.messageCount, actual: messageCount)
			+ AGFitGoldenJSON.differences("messageCounts", expected: expected.messageCounts, actual: messageCounts)
			+ AGFitGoldenJSON.differences("summaryMessages", expected: expected.summaryMessages, actual: summaryMessages)
			+ AGFitGoldenJSON.differences("window", expected: expected.window, actual: window)
	}
}
