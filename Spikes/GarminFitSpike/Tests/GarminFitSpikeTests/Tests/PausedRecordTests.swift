//
//  PausedRecordTests.swift
//  GarminFitSpikeTests
//

import Foundation
import Testing
import FITSwiftSDK
import FitDataProtocol
import AGFitCore

/// The Paused Record checks of the migration plan (Phase 0).
///
/// Read checks and save checks for message 65280, and a comparison of the conversion output of
/// `AGFitPausedRecordConverter` (fork) and `GarminPausedRecordConverter` (spike port).
@Suite(.serialized)
struct PausedRecordTests {

	static let pausedNumber: UInt16 = 65280

	/// The fork `setDistance` truncates, and the Garmin `setDistance` rounds. Thus a shifted distance can differ by one step (1 cm).
	static let conversionPermissions = CanonicalPermissions(permitsOneStep: true)

	// MARK: - Read checks

	@Test func pausedRecordsAreReadByBothDecoders() throws {
		let fixture = SpikeActivityFixture.make()
		let expected = fixture.expectedCanonical
		let expectedPaused = expected.enumerated().filter { $0.element.messageNumber == Self.pausedNumber }
		let fileB = try GarminFixtureEncoder.encode(fixture)
		let fileA = try ForkFixtureEncoder.encode(fixture).data

		var text = "# Paused Records: read checks\n\n"
		text += "Fixture: \(expectedPaused.count) Paused Records, "
		text += "\(expectedPaused.filter { $0.element.developerFields.isEmpty == false }.count) with developer fields.\n\n"
		text += "| file | decoder | count | same position | same fields | same developer fields | AGFitReader type |\n|---|---|---|---|---|---|---|\n"

		for (fileName, data, permissions) in [("B (Garmin)", fileB, CanonicalPermissions.none), ("A (fork)", fileA, EncoderComparisonTests.forkPermissions)] {
			let reader = try SpikeSaving.forkRead(data)
			let readerPaused = reader.messages.filter { $0 is PausedMessage }.count
			for (decoderName, actual) in [("fork", ForkCanonicalDecoder.decode(data).messages), ("Garmin", GarminCanonicalDecoder.decode(data).messages)] {
				let actualOrdered = actual.filter { CanonicalComparison.unorderedMessageNumbers.contains($0.messageNumber) == false }
				let expectedOrdered = expected.filter { CanonicalComparison.unorderedMessageNumbers.contains($0.messageNumber) == false }
				let positions = expectedOrdered.indices.filter { expectedOrdered[$0].messageNumber == Self.pausedNumber }
				let actualPositions = actualOrdered.indices.filter { actualOrdered[$0].messageNumber == Self.pausedNumber }
				var fieldFailures = 0
				var developerFailures = 0
				for position in positions where actualOrdered.indices.contains(position) {
					let failures = CanonicalComparison.fieldDifferences(index: position, expected: expectedOrdered[position],
																		actual: actualOrdered[position], permissions: permissions)
						.filter { $0.permittedReason == nil }
					fieldFailures += failures.filter { $0.field.hasPrefix("dev") == false }.count
					developerFailures += failures.filter { $0.field.hasPrefix("dev") }.count
				}
				let samePosition = positions == actualPositions
				text += "| \(fileName) | \(decoderName) | \(actualPositions.count) | \(samePosition) | \(fieldFailures == 0) | \(developerFailures == 0) | \(readerPaused) PausedMessage |\n"
				#expect(samePosition, "\(fileName) \(decoderName): Paused Record positions")
				#expect(fieldFailures == 0, "\(fileName) \(decoderName): Paused Record fields")
				#expect(developerFailures == 0, "\(fileName) \(decoderName): Paused Record developer fields")
			}
			#expect(readerPaused == expectedPaused.count, "\(fileName): AGFitReader Paused Records")
		}

		let roam = try SpikeSupport.resource("2026-11-27-033717-ELEMNT-ROAM-2373-556-0.fit")
		let garminRoam = SpikeSaving.garminRead(roam).filter { $0.mesgNum == Self.pausedNumber }
		let forkRoam = try SpikeSaving.forkRead(roam).messages.filter { $0 is PausedMessage }
		text += "\nELEMNT ROAM file: Garmin decoder gives \(garminRoam.count) messages 65280 (name \"\(garminRoam.first?.name ?? "-")\"), "
		text += "AGFitReader gives \(forkRoam.count) PausedMessage.\n"
		#expect(garminRoam.count == forkRoam.count)
		SpikeSupport.writeReport(text, name: "paused-read.md")
	}

	// MARK: - Conversion checks

	/// One conversion: which pause run, and which Paused Records of it.
	struct Scenario {
		let name: String
		/// The index of the pause run in the file (0 = first run of Paused Records).
		let run: Int
		/// The part of the run to convert.
		let part: (Int) -> Range<Int>
	}

	static let scenarios = [
		Scenario(name: "all of the 5 s pause", run: 0, part: { 0..<$0 }),
		Scenario(name: "the first 30 Paused Records of the 60 s pause (before the Lap)", run: 1, part: { _ in 0..<30 }),
		Scenario(name: "the middle 100 Paused Records of the 10 min pause", run: 3, part: { _ in 250..<350 }),
		Scenario(name: "the trailing Paused Records before the Session", run: 4, part: { 0..<$0 }),
	]

	/// Scenarios on the ELEMNT ROAM file. Its Paused Records have GPS positions that change, so the distance steps run.
	static let roamScenarios = [
		Scenario(name: "ROAM: all of the first pause", run: 0, part: { 0..<$0 }),
		Scenario(name: "ROAM: the middle of the second pause", run: 1, part: { count in (count / 4)..<max(count / 4 + 1, count * 3 / 4) }),
	]

	@Test func conversionGivesTheSameOutput() throws {
		let fixture = SpikeActivityFixture.make()
		var text = "# Paused Records: conversion checks\n\n"
		text += "Fork: `AGFitPausedRecordConverter` then `AGFitWriter`. "
		text += "Garmin: `GarminPausedRecordConverter` (spike port) then `Encoder`. The summary messages are not rebuilt.\n\n"
		var failures = 0

		let inputs: [(Data, [Scenario])] = [
			(try GarminFixtureEncoder.encode(fixture), Self.scenarios),
			(try SpikeSupport.resource("2026-11-27-033717-ELEMNT-ROAM-2373-556-0.fit"), Self.roamScenarios),
		]
		for (fileB, scenarios) in inputs {
		for scenario in scenarios {
			// Fork conversion.
			let reader = try SpikeSaving.forkRead(fileB)
			let forkRuns = Self.runs(reader.messages.map { $0 is PausedMessage }, boundaries: reader.messages.map(Self.isForkBoundary))
			guard forkRuns.indices.contains(scenario.run) else {
				Issue.record("\(scenario.name): the file has \(forkRuns.count) pause runs")
				continue
			}
			let forkRun = forkRuns[scenario.run]
			let forkIndices = Array(forkRun[scenario.part(forkRun.count)])
			let forkResult = AGFitPausedRecordConverter().convert(messages: reader.messages, selection: IndexSet(forkIndices))
			guard case .success(let conversion) = forkResult else {
				Issue.record("fork conversion failed: \(forkResult)")
				continue
			}
			let forkFile = try SpikeSaving.forkSave(messages: conversion.messages, fieldDescriptions: reader.fieldDescriptions)

			// Garmin conversion.
			let garminMessages = SpikeSaving.garminRead(fileB)
			let garminRuns = Self.runs(garminMessages.map { $0.mesgNum == Self.pausedNumber },
									   boundaries: garminMessages.map(Self.isGarminBoundary))
			let garminRun = garminRuns[scenario.run]
			let garminIndices = Array(garminRun[scenario.part(garminRun.count)])
			let converted = try GarminPausedRecordConverter.convert(messages: garminMessages, pausedIndices: garminIndices)
			let garminFile = SpikeSaving.garminSave(converted)

			let reference = ForkCanonicalDecoder.decode(forkFile).messages
			text += "## \(scenario.name)\n\n"
			let eventTypes = reader.messages.compactMap { ($0 as? EventMessage).flatMap { $0.event == .timer ? $0.eventType : nil } }
			text += "Timer event types in the file: \(Dictionary(grouping: eventTypes, by: { "\($0)" }).mapValues(\.count))\n\n"
			text += "Converted: fork \(conversion.convertedCount), Garmin \(garminIndices.count). "
			text += "Fork added distance \(conversion.addedDistance) m, removed \(conversion.removedEventCount) event(s), added \(conversion.addedEventCount) event(s).\n\n"
			let records = reference.filter { $0.messageNumber == 20 }.count
			let paused = reference.filter { $0.messageNumber == Self.pausedNumber }.count
			text += "After the conversion (fork file): \(records) Records, \(paused) Paused Records.\n\n"
			for (title, actual) in [("fork file read by Garmin", GarminCanonicalDecoder.decode(forkFile).messages),
									("Garmin file read by fork", ForkCanonicalDecoder.decode(garminFile).messages),
									("Garmin file read by Garmin", GarminCanonicalDecoder.decode(garminFile).messages)] {
				let report = CanonicalReport(title: "\(title) (expected: fork file read by fork)", expected: reference, actual: actual,
											 differences: CanonicalComparison.differences(expected: reference, actual: actual, permissions: Self.conversionPermissions))
				text += report.text
				failures += report.failures.count
			}
			#expect(conversion.convertedCount == garminIndices.count)
		}
		}
		SpikeSupport.writeReport(text, name: "paused-conversion.md")
		#expect(failures == 0, "See Reports/paused-conversion.md")
	}

	// MARK: - Helpers

	/// The runs of Paused Records. A run ends at a boundary (a Record, a timer event or a summary message).
	static func runs(_ isPaused: [Bool], boundaries: [Bool]) -> [[Int]] {
		var result: [[Int]] = []
		var current: [Int] = []
		for index in isPaused.indices {
			if isPaused[index] {
				current.append(index)
			} else if boundaries[index], current.isEmpty == false {
				result.append(current)
				current = []
			}
		}
		if current.isEmpty == false { result.append(current) }
		return result
	}

	static func isForkBoundary(_ message: FitMessage) -> Bool {
		switch message {
		case is PausedMessage: false
		case is RecordMessage, is LapMessage, is SessionMessage, is ActivityMessage: true
		case let event as EventMessage: event.event == .timer
		default: false
		}
	}

	static func isGarminBoundary(_ mesg: Mesg) -> Bool {
		switch mesg.mesgNum {
		case pausedNumber: false
		case MesgNum.record.rawValue, MesgNum.lap.rawValue, MesgNum.session.rawValue, MesgNum.activity.rawValue: true
		case MesgNum.event.rawValue: GarminPausedRecordConverter.isTimerEvent(mesg)
		default: false
		}
	}
}
