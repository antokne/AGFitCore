//
//  AGFitGoldenRecordingTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import XCTest
import AGCore
@testable import AGFitCore

/// Golden test for the recording path that Veloscope uses (`AGActivityRecorderSafeData.writeFitFile` in AGFitnessCore).
///
/// The test fills an `AGAccumulator` with a ride that has radar data, writes the file with `AGFitAccumulatorConverter`,
/// reads it again, and compares it with `Golden/Snapshots/recording-radar.json`.
/// The snapshot has the developer fields of each Record, so it checks the radar developer data.
final class AGFitGoldenRecordingTests: XCTestCase {

	private var savedEnvironment: AGFitGoldenEnvironment.Saved?
	private var url: URL?

	override func setUp() {
		savedEnvironment = AGFitGoldenEnvironment.pin()
	}

	override func tearDown() {
		savedEnvironment?.restore()
		if let url {
			try? FileManager.default.removeItem(at: url)
		}
	}

	func testRecordingWithRadarData() async throws {
		let accumulator = try Self.rideWithRadar()
		let url = try XCTUnwrap(URL.tempFitFile())
		self.url = url

		// The same steps as AGActivityRecorderSafeData.writeFitFile.
		var config = AGFitConverterConfig(name: "Veloscope", sport: .cycling, subSport: .road, metric: true)
		config.developerData = AGFitDeveloperData.generateMyBikeTrafficDeveloperData(index: 0, from: accumulator)
		let converter = AGFitAccumulatorConverter(config: config, accumulator: accumulator, fitWriter: AGFitWriter(fileURL: url))
		let convertError = await converter.convertToFitMessages()
		XCTAssertNil(convertError)
		let writeError = await converter.write()
		XCTAssertNil(writeError)

		let snapshot = AGFitGoldenFileSnapshot(url: url)
		XCTAssertGreaterThan(snapshot.messages.filter { $0.devDataFields.contains("radar_ranges") }.count, 1000)
		try AGFitGoldenStore.assertMatches(snapshot, name: "recording-radar")
	}

	/// A 20 minute ride: 10 minutes, a 1 minute pause, then 9 minutes.
	///
	/// Each second has speed, distance, altitude, position, heart rate, cadence, power and radar data.
	/// The radar sees 0 to 3 cars. It is disconnected (status 0) for 30 seconds.
	static func rideWithRadar() throws -> AGAccumulator {
		let accumulator = AGAccumulator()
		let start = Date(timeIntervalSince1970: 1_764_000_000)
		accumulator.event(event: .start, at: start)

		var distance = 0.0
		for second in 1...1200 {
			let date = start.addingTimeInterval(TimeInterval(second))
			if second == 600 {
				accumulator.event(event: .pause, at: date)
			}
			if second == 660 {
				accumulator.event(event: .resume, at: date)
			}
			guard second < 600 || second >= 660 else { continue }

			let speed = 8 + Double(second % 40) / 10
			distance += speed
			try accumulator.accumulate(date: date, value: speed, type: .speed)
			try accumulator.accumulate(date: date, value: distance, type: .distance)
			try accumulator.accumulate(date: date, value: 40 + Double(second % 120) / 4, type: .altitude)
			try accumulator.accumulate(date: date, value: -41.29 + Double(second) * 0.00005, type: .latitude)
			try accumulator.accumulate(date: date, value: 174.78 + Double(second) * 0.00004, type: .longitude)
			try accumulator.accumulate(date: date, value: 3, type: .verticalAccuracy)
			try accumulator.accumulate(date: date, value: Double(120 + second % 30), type: .hr)
			try accumulator.accumulate(date: date, value: Double(80 + second % 15), type: .cadence)
			try accumulator.accumulate(date: date, value: Double(150 + second % 90), type: .power)
			try addRadar(to: accumulator, second: second, date: date)
		}
		accumulator.event(event: .stop, at: start.addingTimeInterval(1201))
		return accumulator
	}

	/// The radar values that AGRadarProcessor in AGFitnessCore adds each second.
	private static func addRadar(to accumulator: AGAccumulator, second: Int, date: Date) throws {
		let isConnected = (900..<930).contains(second) == false
		let carCount = second % 4
		let ranges = (0..<carCount).map { Double(150 - ($0 * 40) - (second % 30) * 4) }
		let speeds = (0..<carCount).map { Double(10 + $0 * 5) }
		try accumulator.accumulate(date: date, arrayValue: AGDataTypeArrayValue(type: .radarRanges, values: ranges))
		try accumulator.accumulate(date: date, arrayValue: AGDataTypeArrayValue(type: .radarSpeeds, values: speeds))
		try accumulator.accumulate(date: date, value: Double(carCount), type: .radarTargetCount)
		try accumulator.accumulate(date: date, value: Double(second / 30), type: .radarTargetTotalCount)
		if second % 30 == 0 {
			try accumulator.accumulate(date: date, value: Double(5 + second % 7), type: .radarPassingSpeed)
			try accumulator.accumulate(date: date, value: Double(40 + second % 11), type: .radarPassingSpeedAbs)
		}
		try accumulator.accumulate(date: date, value: isConnected ? 1 : 0, type: .radarStatus)
	}
}
