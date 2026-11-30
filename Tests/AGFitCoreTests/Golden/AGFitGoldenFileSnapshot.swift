//
//  AGFitGoldenFileSnapshot.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
@testable import AGFitCore

/// The golden snapshot of one FIT file: what the app shows for it.
///
/// It has the message counts and order, the timeline text of each message, the summary card values,
/// and the chart samples. The Garmin SDK backend must give the same snapshot (migration plan, Phase 1).
struct AGFitGoldenFileSnapshot: AGFitGoldenSnapshotProtocol {
	var environment: AGFitGoldenEnvironment
	/// Message count by global message number. The key is the number as text.
	var messageCounts: [String: Int]
	var messageRuns: [AGFitGoldenMessageRun]
	var messages: [AGFitGoldenMessage]
	var sessions: [AGFitGoldenCards.Values]
	var laps: [AGFitGoldenCards.Values]
	var devices: [AGFitGoldenCards.Values]
	var segments: [AGFitGoldenCards.Values]
	var course: [AGFitGoldenCards.Values]
	var coursePoints: [AGFitGoldenCards.Values]
	var activity: [AGFitGoldenCards.Values]
	/// The chart series that have values, by `AGFitSmoothableType` raw value.
	var chartHasValues: [String: Bool]
	var samples: [AGFitGoldenSample]

	/// Reads the file with `AGFitFileContents`, as FitViewer does, and makes the snapshot.
	///
	/// The snapshot reads the message text after it makes the view models, as the app shows the timeline after the read.
	/// This order is important: `AGFitActivityViewModel` sets the formatter time zone.
	init(url: URL, backend: AGFitBackend = .fitDataProtocol) {
		let rawModel = AGRawFitViewModel()
		let models = AGFitFileContents(rawFitViewModel: rawModel)
		models.read(from: url, backend: backend)
		let messages = rawModel.allFitMessages
		environment = .current

		var counts: [String: Int] = [:]
		for message in messages {
			counts[String(message.globalNumber), default: 0] += 1
		}
		messageCounts = counts
		messageRuns = AGFitGoldenMessageRun.runs(messages)

		sessions = models.sessions.enumerated().map { AGFitGoldenCards.session($0.element, index: $0.offset) }
		laps = models.sessions.enumerated().flatMap { session in
			session.element.laps.enumerated().map {
				AGFitGoldenCards.lap($0.element, session: session.offset, index: $0.offset)
			}
		}
		let devices = models.config.devices
		self.devices = devices.keys.sorted().compactMap { key in devices[key].map { AGFitGoldenCards.device($0, key: key) } }
		segments = models.segments.map(AGFitGoldenCards.segment)
		course = models.course.map { [AGFitGoldenCards.course($0)] } ?? []
		coursePoints = models.course?.coursePoints.map(AGFitGoldenCards.coursePoint) ?? []
		activity = models.activity.map { [AGFitGoldenCards.activity($0)] } ?? []

		var hasValues: [String: Bool] = [:]
		for (type, value) in models.samples.hasValues {
			hasValues[String(type.rawValue)] = value
		}
		chartHasValues = hasValues
		samples = models.samples.samples.map(AGFitGoldenSample.init)

		self.messages = AGFitGoldenMessage.list(messages)
	}

	func jsonText() throws -> String {
		var json = AGFitGoldenJSON()
		try json.add("environment", environment)
		try json.add("messageCounts", messageCounts)
		try json.addLines("messageRuns", messageRuns)
		try json.addLines("sessions", sessions)
		try json.addLines("laps", laps)
		try json.addLines("devices", devices)
		try json.addLines("segments", segments)
		try json.addLines("course", course)
		try json.addLines("coursePoints", coursePoints)
		try json.addLines("activity", activity)
		try json.add("chartHasValues", chartHasValues)
		try json.addLines("messages", messages)
		try json.addLines("samples", samples)
		return json.text
	}

	func differences(from expected: AGFitGoldenFileSnapshot) -> [String] {
		AGFitGoldenJSON.differences("messageCounts", expected: expected.messageCounts, actual: messageCounts)
			+ AGFitGoldenJSON.differences("messageRuns", expected: expected.messageRuns, actual: messageRuns)
			+ AGFitGoldenJSON.differences("sessions", expected: expected.sessions, actual: sessions)
			+ AGFitGoldenJSON.differences("laps", expected: expected.laps, actual: laps)
			+ AGFitGoldenJSON.differences("devices", expected: expected.devices, actual: devices)
			+ AGFitGoldenJSON.differences("segments", expected: expected.segments, actual: segments)
			+ AGFitGoldenJSON.differences("course", expected: expected.course, actual: course)
			+ AGFitGoldenJSON.differences("coursePoints", expected: expected.coursePoints, actual: coursePoints)
			+ AGFitGoldenJSON.differences("activity", expected: expected.activity, actual: activity)
			+ AGFitGoldenJSON.differences("chartHasValues", expected: expected.chartHasValues, actual: chartHasValues)
			+ AGFitGoldenJSON.differences("messages", expected: expected.messages, actual: messages)
			+ AGFitGoldenJSON.differences("samples", expected: expected.samples, actual: samples)
	}
}
