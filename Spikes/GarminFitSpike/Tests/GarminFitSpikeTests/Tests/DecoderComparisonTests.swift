//
//  DecoderComparisonTests.swift
//  GarminFitSpikeTests
//

import Foundation
import Testing
import FITSwiftSDK

/// The decoder comparison test of the migration plan (Phase 0).
///
/// The test decodes each real file with both decoders and compares the canonical forms.
/// The fork result is the "expected" side. Each difference is in the report.
@Suite(.serialized)
struct DecoderComparisonTests {

	@Test func decodersAgreeOnRealFiles() throws {
		var text = "# Decoder comparison on real files\n\n"
		text += "Expected: fork decoder. Actual: Garmin decoder. No difference is permitted.\n\n"
		var totalFailures = 0

		for name in SpikeSupport.realFiles {
			let data = try SpikeSupport.resource(name)
			let fork = ForkCanonicalDecoder.decode(data)
			let garmin = GarminCanonicalDecoder.decode(data)
			let garminWithoutCrc = GarminCanonicalDecoder.decode(data, checksCrc: false)

			let differences = CanonicalComparison.differences(expected: fork.messages, actual: garminWithoutCrc.messages, permissions: .none)
			let report = CanonicalReport(title: name, expected: fork.messages, actual: garminWithoutCrc.messages, differences: differences)
			text += report.text
			text += "- Fork decode error: \(fork.error.map { "\($0)" } ?? "none")\n"
			text += "- Garmin decode error (CRC check on): \(garmin.error.map { "\($0)" } ?? "none")\n"
			text += "- Garmin decode error (CRC error ignored): \(garminWithoutCrc.error.map { "\($0)" } ?? "none")\n"
			text += "- Garmin messages with expanded component fields: \(garminWithoutCrc.expandedFieldCount)\n"
			let unknown = Dictionary(grouping: garminWithoutCrc.rawMessages.filter { $0.name == "unknown" }, by: \.mesgNum).mapValues(\.count)
			text += "- Messages that are not in the Garmin profile (number: count): \(unknown.sorted { $0.key < $1.key })\n"
			let forkUnknown = Dictionary(grouping: fork.rawMessages.filter { "\(type(of: $0))" == "UnknownMessage" }, by: \.globalNumber).mapValues(\.count)
			text += "- Messages that the fork keeps as UnknownMessage (number: count): \(forkUnknown.sorted { $0.key < $1.key })\n\n"
			totalFailures += report.failures.count
		}

		SpikeSupport.writeReport(text, name: "decoder-comparison.md")
		#expect(totalFailures == 0, "See Reports/decoder-comparison.md")
	}
}
