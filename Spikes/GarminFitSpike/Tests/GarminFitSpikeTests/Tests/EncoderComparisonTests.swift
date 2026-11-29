//
//  EncoderComparisonTests.swift
//  GarminFitSpikeTests
//

import Foundation
import Testing

/// The encoder comparison test of the migration plan (Phase 0).
///
/// The test encodes one fixture with each library (file A: fork, file B: Garmin).
/// Then it decodes each file with each library. It does 3 checks:
///
/// 1. File B, with each decoder, is the same as the source. No difference is permitted.
/// 2. The two decoders give the same result for file A. No difference is permitted.
/// 3. File A, with each decoder, is the same as the source, but for the known fork behaviors in `forkPermissions`.
@Suite(.serialized)
struct EncoderComparisonTests {

	/// The known behaviors of the fork encoder. The report shows each one with its reason.
	static let forkPermissions = CanonicalPermissions(
		fieldRules: [
			.init(messageNumbers: [206], fieldNumbers: [6, 7], kinds: [.extraField],
				  reason: "fork writes the default scale (1) and offset (0) in each field description"),
		],
		developerRules: [
			.init(messageNumbers: [18], keys: [FixtureDeveloperKeys.bikeName], kinds: [.developerValue],
				  reason: "FORK DEFECT: a String developer value writes the bytes of the Swift String value, not UTF-8 text"),
		],
		equivalentFields: [
			.init(messageNumbers: [20, 65280], standard: 6, enhanced: 73, reason: "fork writes speed in enhanced_speed (73)"),
			.init(messageNumbers: [20, 65280], standard: 2, enhanced: 78, reason: "fork writes altitude in enhanced_altitude (78)"),
		],
		permitsOneStep: true)

	/// The two decoders must agree, but for invalid UTF-8 in a string (the fork defect above).
	static let decoderAgreementPermissions = CanonicalPermissions(
		developerRules: [
			.init(messageNumbers: [18], keys: [FixtureDeveloperKeys.bikeName], kinds: [.developerValue],
				  reason: "Garmin changes invalid UTF-8 to U+FFFD. The fork keeps the bytes"),
		],
		permitsOneStep: false)

	@Test func encodersWriteTheSameData() throws {
		let fixture = SpikeActivityFixture.make()
		let expected = fixture.expectedCanonical

		let (forkOutput, forkEncodeTime) = try SpikeSupport.timed { try ForkFixtureEncoder.encode(fixture) }
		let (garminData, garminEncodeTime) = try SpikeSupport.timed { try GarminFixtureEncoder.encode(fixture) }
		let fileA = forkOutput.data
		let fileB = garminData
		SpikeSupport.writeFile(fileA, name: "fixture-A-fork.fit")
		SpikeSupport.writeFile(fileB, name: "fixture-B-garmin.fit")

		let aFork = ForkCanonicalDecoder.decode(fileA)
		let aGarmin = GarminCanonicalDecoder.decode(fileA)
		let bFork = ForkCanonicalDecoder.decode(fileB)
		let bGarmin = GarminCanonicalDecoder.decode(fileB)

		var text = "# Encoder comparison\n\n"
		text += "Fixture: \(fixture.messages.count) messages, \(fixture.records.count) Records and Paused Records "
		text += "(\(fixture.records.filter(\.isPaused).count) Paused Records).\n\n"
		text += "Debug build. Use the release numbers in `performance.md` for speed.\n\n"
		text += "| step | time | size (bytes) |\n|---|---|---|\n"
		text += "| fork encode (A) | \(ms(forkEncodeTime)) | \(fileA.count) |\n"
		text += "| Garmin encode (B) | \(ms(garminEncodeTime)) | \(fileB.count) |\n"
		text += "| fork decode A | \(ms(aFork.decodeSeconds)) | |\n"
		text += "| Garmin decode A | \(ms(aGarmin.decodeSeconds)) | |\n"
		text += "| fork decode B | \(ms(bFork.decodeSeconds)) | |\n"
		text += "| Garmin decode B | \(ms(bGarmin.decodeSeconds)) | |\n\n"
		text += "Fork developer values that `addDeveloperData` did not encode: \(Dictionary(grouping: forkOutput.report.failedDeveloperValues, by: { $0 }).mapValues(\.count))\n\n"
		text += "Garmin decoder: messages with expanded component fields (left out of the canonical form): A \(aGarmin.expandedFieldCount), B \(bGarmin.expandedFieldCount).\n\n"

		// Check 1: file B is the same as the source.
		text += "# Check 1: Garmin file (B) against the source. No difference permitted.\n\n"
		var check1Failures = 0
		for (title, result) in [("B decoded by fork", bFork.messages), ("B decoded by Garmin", bGarmin.messages)] {
			let report = CanonicalReport(title: title, expected: expected, actual: result,
										 differences: CanonicalComparison.differences(expected: expected, actual: result, permissions: .none))
			text += report.text
			check1Failures += report.failures.count
		}

		// Check 2: the two decoders agree on file A.
		text += "# Check 2: fork decoder and Garmin decoder on file A. They must agree.\n\n"
		let agreement = CanonicalReport(title: "A: fork decoder (expected) and Garmin decoder (actual)",
										expected: aFork.messages, actual: aGarmin.messages,
										differences: CanonicalComparison.differences(expected: aFork.messages, actual: aGarmin.messages,
																					 permissions: Self.decoderAgreementPermissions))
		text += agreement.text

		// Check 3: file A is the same as the source, but for the known fork behaviors.
		text += "# Check 3: fork file (A) against the source, with the known fork behaviors permitted.\n\n"
		var check3Failures = 0
		for (title, result) in [("A decoded by fork", aFork.messages), ("A decoded by Garmin", aGarmin.messages)] {
			let report = CanonicalReport(title: title, expected: expected, actual: result,
										 differences: CanonicalComparison.differences(expected: expected, actual: result, permissions: Self.forkPermissions))
			text += report.text
			check3Failures += report.failures.count
		}

		text += "# Decode errors\n\n"
		for (title, error) in [("A fork", aFork.error), ("A Garmin", aGarmin.error), ("B fork", bFork.error), ("B Garmin", bGarmin.error)] {
			text += "- \(title): \(error.map { "\($0)" } ?? "none")\n"
		}

		SpikeSupport.writeReport(text, name: "encoder-comparison.md")
		#expect(check1Failures == 0, "Check 1 failed. See Reports/encoder-comparison.md")
		#expect(agreement.failures.isEmpty, "Check 2 failed. See Reports/encoder-comparison.md")
		#expect(check3Failures == 0, "Check 3 failed. See Reports/encoder-comparison.md")
	}

	private func ms(_ seconds: Double) -> String {
		"\(Int((seconds * 1000).rounded())) ms"
	}
}
