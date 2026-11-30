//
//  AGFitGoldenGarminTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import XCTest
@testable import AGFitCore

/// Reads each fixture with the Garmin backend and compares the result with the Phase 1 snapshot of the fork
/// (migration plan, Phase 3, step 5).
///
/// The test does not record a second snapshot of each file. It records the list of differences from the fork
/// snapshot in `Snapshots/garmin-differences/<fixture>.txt`. Each difference in that list must be more correct
/// than the fork result, or a permitted difference (see the migration plan). A change in either backend changes
/// the list, and the test fails.
///
/// Chart sample values that differ only by floating-point noise (for example 165.4000000000001 and 165.39999999999998)
/// are not differences.
final class AGFitGoldenGarminTests: XCTestCase {

	static let folderName = "garmin-differences"

	private var savedEnvironment: AGFitGoldenEnvironment.Saved?

	override func setUp() {
		savedEnvironment = AGFitGoldenEnvironment.pin()
	}

	override func tearDown() {
		savedEnvironment?.restore()
	}

	func testWahoo2022() throws { try assertDifferences(.wahoo2022) }
	func testStradale() throws { try assertDifferences(.stradale) }
	func testVeloscope() throws { try assertDifferences(.veloscope) }
	func testElemntRoam() throws { try assertDifferences(.elemntRoam) }
	func testRadarDisconnected() throws { try assertDifferences(.radarDisconnected) }
	func testRoute() throws { try assertDifferences(.route) }

	private func assertDifferences(_ fixture: AGFitFixture, line: UInt = #line) throws {
		let forkURL = AGFitGoldenStore.folder.appending(path: fixture.rawValue + ".json")
		let fork = try JSONDecoder().decode(AGFitGoldenFileSnapshot.self, from: Data(contentsOf: forkURL))
		let garmin = AGFitGoldenFileSnapshot(url: try fixture.url, backend: .garmin)
		if fork.environment != garmin.environment {
			throw XCTSkip("\(fixture.rawValue): the snapshot uses \(fork.environment), but this run uses \(garmin.environment).")
		}

		let differences = garmin.withoutFloatNoise().differences(from: fork.withoutFloatNoise())
		try Self.assertDifferenceList(differences, name: fixture.rawValue, line: line)
	}

	/// Compares the differences with the recorded list `garmin-differences/<name>.txt`, or records the list.
	static func assertDifferenceList(_ differences: [String], name: String, line: UInt = #line) throws {
		let text = "Garmin backend differences from the fork snapshot \(name).json: \(differences.count)\n\n"
			+ differences.joined(separator: "\n") + "\n"

		let folder = AGFitGoldenStore.folder.appending(path: folderName)
		let url = folder.appending(path: name + ".txt")
		if AGFitGoldenStore.isRecording || FileManager.default.fileExists(atPath: url.path) == false {
			try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
			try text.write(to: url, atomically: true, encoding: .utf8)
			XCTFail("Recorded \(folderName)/\(url.lastPathComponent). Check the file, then run the test again.", line: line)
			return
		}

		let expected = try String(contentsOf: url, encoding: .utf8)
		guard expected != text else { return }
		let actualURL = FileManager.default.temporaryDirectory.appending(path: name + ".garmin-differences.txt")
		try? text.write(to: actualURL, atomically: true, encoding: .utf8)
		XCTFail("\(name): the Garmin differences changed. The new list is at \(actualURL.path).", line: line)
	}
}

private extension AGFitGoldenFileSnapshot {
	/// The snapshot with each chart sample number rounded to 9 significant digits.
	func withoutFloatNoise() -> AGFitGoldenFileSnapshot {
		var copy = self
		copy.samples = samples.map { $0.withoutFloatNoise() }
		return copy
	}
}

private extension AGFitGoldenSample {
	func withoutFloatNoise() -> AGFitGoldenSample {
		func round(_ value: Double?) -> Double? {
			guard let value, value != 0 else { return value }
			let scale = pow(10, 8 - floor(log10(abs(value))))
			return (value * scale).rounded() / scale
		}
		var copy = self
		copy.speed = round(speed)
		copy.cadence = round(cadence)
		copy.heartRate = round(heartRate)
		copy.power = round(power)
		copy.latitude = round(latitude)
		copy.longitude = round(longitude)
		copy.gpsAccuracy = round(gpsAccuracy)
		copy.altitude = round(altitude)
		return copy
	}
}
