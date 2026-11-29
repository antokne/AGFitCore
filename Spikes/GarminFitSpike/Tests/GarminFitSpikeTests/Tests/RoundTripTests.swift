//
//  RoundTripTests.swift
//  GarminFitSpikeTests
//

import Foundation
import Testing

/// Q4: a decode and a save keep all data.
///
/// For each file, the test saves it with each library (no change to the messages), reads the saved file
/// with both decoders, and compares the result with the original file. No difference is permitted.
@Suite(.serialized)
struct RoundTripTests {

	@Test func saveKeepsAllData() throws {
		let fixture = SpikeActivityFixture.make()
		let inputs: [(String, Data)] = try [("fixture B (Garmin encoder)", GarminFixtureEncoder.encode(fixture))]
			+ SpikeSupport.realFiles.map { ($0, try SpikeSupport.resource($0)) }

		var text = "# Round trip: read, save, read again\n\n"
		text += "Expected: the original file, decoded by the fork. No difference is permitted.\n\n"
		var failures = 0

		for (name, data) in inputs {
			let original = ForkCanonicalDecoder.decode(data).messages

			let forkReader = try SpikeSaving.forkRead(data)
			let forkSaved = try SpikeSaving.forkSave(messages: forkReader.messages, fieldDescriptions: forkReader.fieldDescriptions)
			let garminSaved = SpikeSaving.garminSave(SpikeSaving.garminRead(data))

			text += "# \(name)\n\n"
			text += "Sizes: original \(data.count), fork save \(forkSaved.count), Garmin save \(garminSaved.count) bytes.\n\n"
			for (title, saved) in [("fork save", forkSaved), ("Garmin save", garminSaved)] {
				for (decoderName, result) in [("fork", ForkCanonicalDecoder.decode(saved).messages),
											  ("Garmin", GarminCanonicalDecoder.decode(saved).messages)] {
					let report = CanonicalReport(title: "\(title), read by \(decoderName)", expected: original, actual: result,
												 differences: CanonicalComparison.differences(expected: original, actual: result, permissions: .none))
					text += report.text
					failures += report.failures.count
				}
			}
		}
		SpikeSupport.writeReport(text, name: "round-trip.md")
		#expect(failures == 0, "See Reports/round-trip.md")
	}
}
