//
//  PerformanceTests.swift
//  GarminFitSpikeTests
//

import Foundation
import Testing
import FITSwiftSDK
import FitDataProtocol
import AGFitCore

/// Q7: decode and encode time of the two libraries. Run with `swift test -c release` for real numbers.
@Suite(.serialized)
struct PerformanceTests {

	@Test func decodeAndEncodeTimes() throws {
		#if DEBUG
		let build = "debug"
		#else
		let build = "release"
		#endif
		var text = "# Performance (\(build) build)\n\n"
		text += "Each time is the best of 3 runs. Decode times do not include the canonical form.\n\n"

		let fixture = SpikeActivityFixture.make()
		let garminBuild = try best { _ = try GarminFixtureEncoder.makeMessages(fixture) }
		let garminMessages = try GarminFixtureEncoder.makeMessages(fixture)
		let garminWrite = try best {
			let encoder = Encoder()
			encoder.write(mesgs: garminMessages)
			_ = encoder.close()
		}
		let forkEncode = try best { _ = try ForkFixtureEncoder.encode(fixture) }
		text += "## Fixture encode (\(fixture.messages.count) messages)\n\n"
		text += "| step | time |\n|---|---|\n"
		text += "| Garmin: make messages with the typed setters | \(ms(garminBuild)) |\n"
		text += "| Garmin: Encoder.write and close | \(ms(garminWrite)) |\n"
		text += "| fork: make messages and FitFileEncoder.encode | \(ms(forkEncode)) |\n\n"

		text += "## Decode\n\n"
		text += "| file | size | messages (Garmin) | Garmin decode | fork decode |\n|---|---|---|---|---|\n"
		let fileA = try ForkFixtureEncoder.encode(fixture).data
		let inputs: [(String, Data)] = try [("fixture B (Garmin encoder)", GarminFixtureEncoder.encode(fixture)), ("fixture A (fork encoder)", fileA)]
			+ SpikeSupport.realFiles.map { ($0, try SpikeSupport.resource($0)) }
		for (name, data) in inputs {
			var count = 0
			let garmin = try best {
				let listener = CountingListener()
				let decoder = Decoder(stream: FITSwiftSDK.InputStream(data: data))
				decoder.addMesgListener(listener)
				try? decoder.read()
				count = listener.count
			}
			let fork = try best {
				var decoder = FitFileDecoder(crcCheckingStrategy: .ignore, keepsUnknownMessages: true)
				try? decoder.decode(data: data, messages: AGFitReader.defaultMessages) { _ in }
			}
			text += "| \(name) | \(data.count) | \(count) | \(ms(garmin)) | \(ms(fork)) |\n"
		}
		SpikeSupport.writeReport(text, name: "performance-\(build).md")
	}

	private func best(_ work: () throws -> Void) throws -> Double {
		var times: [Double] = []
		for _ in 0..<3 {
			let (_, seconds) = try SpikeSupport.timed(work)
			times.append(seconds)
		}
		return times.min() ?? 0
	}

	private func ms(_ seconds: Double) -> String {
		"\(Int((seconds * 1000).rounded())) ms"
	}
}

private final class CountingListener: MesgListener {
	var count = 0
	func onMesg(_ mesg: Mesg) throws {
		count += 1
	}
}
