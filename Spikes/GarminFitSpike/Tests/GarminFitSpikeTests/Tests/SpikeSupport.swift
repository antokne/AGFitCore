//
//  SpikeSupport.swift
//  GarminFitSpikeTests
//

import Foundation

/// Shared helpers for the spike tests.
enum SpikeSupport {

	/// The `Reports` folder of the spike package. The tests write their reports there.
	static var reportsDirectory: URL {
		let url = URL(filePath: #filePath)
			.deletingLastPathComponent() // Tests
			.deletingLastPathComponent() // GarminFitSpikeTests
			.deletingLastPathComponent() // Tests
			.deletingLastPathComponent() // GarminFitSpike
			.appending(path: "Reports")
		try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
		return url
	}

	static func writeReport(_ text: String, name: String) {
		let url = reportsDirectory.appending(path: name)
		try? text.write(to: url, atomically: true, encoding: .utf8)
		print(text)
	}

	/// Runs the work and returns its result and the time in seconds.
	static func timed<T>(_ work: () throws -> T) rethrows -> (T, Double) {
		let clock = ContinuousClock()
		var result: T?
		let duration = try clock.measure { result = try work() }
		let seconds = Double(duration.components.seconds) + Double(duration.components.attoseconds) / 1e18
		return (result!, seconds)
	}

	static func resource(_ name: String) throws -> Data {
		guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "Resources") else {
			throw CocoaError(.fileNoSuchFile)
		}
		return try Data(contentsOf: url)
	}

	static let realFiles = [
		"2022-01-05-12-09-29.fit",
		"2023-06-21-111726-Stradale.fit",
		"2023-06-23-164718-Veloscope.fit",
		"2026-11-27-033717-ELEMNT-ROAM-2373-556-0.fit",
		"radar-disconnected.fit",
	]

	/// Writes the data to the Reports folder, so FitCSVTool can read it.
	@discardableResult
	static func writeFile(_ data: Data, name: String) -> URL {
		let url = reportsDirectory.appending(path: name)
		try? data.write(to: url)
		return url
	}
}
