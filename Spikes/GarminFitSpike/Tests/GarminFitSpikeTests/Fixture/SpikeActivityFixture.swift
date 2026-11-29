//
//  SpikeActivityFixture.swift
//  GarminFitSpikeTests
//

import Foundation

/// A deterministic cycling activity for the encoder comparison test.
///
/// The activity has 2 hours of 1 s Records and 3 pauses (5 s, 60 s and 10 minutes) with Paused Records.
/// The 60 s pause has a Lap boundary in it. A Paused Record is the last data message before the summary messages.
/// It also has gaps, a maximum value, an invalid value, negative altitudes and temperatures, and developer data.
struct SpikeActivityFixture {

	/// FIT time (seconds since 1989-12-31 00:00 UTC) of the start.
	static let startTime: UInt32 = 1_101_000_000
	static let movingSeconds = 7200
	/// The pauses: moving second after which the pause starts, and its length in seconds.
	static let pauses: [(afterMovingSecond: Int, length: Int)] = [(1800, 5), (3600, 60), (5400, 600)]
	/// The moving second at which Lap 2 ends.
	static let lap2EndMovingSecond = 4800
	/// The number of Paused Records after the last timer stop.
	static let trailingPausedRecords = 3

	let messages: [FixtureMessage]

	var descriptions: [CanonicalDeveloperKey: FixtureFieldDescription] {
		var result: [CanonicalDeveloperKey: FixtureFieldDescription] = [:]
		for case .fieldDescription(let description) in messages {
			result[description.key] = description
		}
		return result
	}

	/// The expected canonical messages, in file order.
	var expectedCanonical: [CanonicalMessage] {
		let descriptions = descriptions
		return messages.map { message in
			switch message {
			case .fileId(let value): value.canonical
			case .developerDataId(let value): value.canonical
			case .fieldDescription(let value): value.canonical
			case .deviceInfo(let value): value.canonical
			case .event(let value): value.canonical
			case .record(let value): value.canonical(descriptions: descriptions)
			case .lap(let value): value.canonical
			case .session(let value): value.canonical
			case .activity(let value): value.canonical
			}
		}
	}

	var records: [FixtureRecord] {
		messages.compactMap { if case .record(let record) = $0 { record } else { nil } }
	}

	// MARK: - Generator

	static func make() -> SpikeActivityFixture {
		var messages: [FixtureMessage] = []
		let start = startTime

		messages.append(.fileId(FixtureFileId(timeCreated: start)))
		messages.append(.developerDataId(FixtureDeveloperDataId(dataIndex: 0, applicationId: Array(0x10...0x1F), applicationVersion: 105)))
		messages.append(.fieldDescription(FixtureFieldDescription(dataIndex: 0, fieldNumber: 0, baseType: .sint16, name: "radar_ranges", units: "m", nativeMessageNumber: 20)))
		messages.append(.fieldDescription(FixtureFieldDescription(dataIndex: 0, fieldNumber: 1, baseType: .uint8, name: "radar_speeds", units: "m/s", nativeMessageNumber: 20)))
		messages.append(.fieldDescription(FixtureFieldDescription(dataIndex: 0, fieldNumber: 2, baseType: .uint16, name: "radar_current", units: nil, nativeMessageNumber: 20)))
		messages.append(.developerDataId(FixtureDeveloperDataId(dataIndex: 1, applicationId: Array(0x20...0x2F), applicationVersion: 7)))
		messages.append(.fieldDescription(FixtureFieldDescription(dataIndex: 1, fieldNumber: 0, baseType: .float32, name: "watts_per_kg", units: "W/kg", nativeMessageNumber: 20)))
		messages.append(.fieldDescription(FixtureFieldDescription(dataIndex: 1, fieldNumber: 1, baseType: .uint16, name: "motor_speed", units: "rpm", nativeMessageNumber: 20)))
		messages.append(.fieldDescription(FixtureFieldDescription(dataIndex: 1, fieldNumber: 2, baseType: .string, name: "bike_name", units: nil, nativeMessageNumber: 18)))
		messages.append(.deviceInfo(FixtureDeviceInfo(timestamp: start, deviceIndex: 0, manufacturer: 32, serialNumber: 1_234_567, product: 41, softwareVersion: 2_030, productName: "Head unit")))
		messages.append(.deviceInfo(FixtureDeviceInfo(timestamp: start, deviceIndex: 1, manufacturer: 1, serialNumber: 7_654_321, product: 2_697, softwareVersion: 1_150, productName: nil)))
		messages.append(.deviceInfo(FixtureDeviceInfo(timestamp: start, deviceIndex: 2, manufacturer: 69, serialNumber: 99_001, product: 3, softwareVersion: 425, productName: "Radar")))
		messages.append(.event(FixtureEvent(timestamp: start, eventType: FixtureEvent.start)))

		var state = GeneratorState(time: start)
		var lapRecords: [FixtureRecord] = []
		var lapStartTime = start
		var laps: [FixtureLap] = []
		var allMovingRecords: [FixtureRecord] = []

		func closeLap(at time: UInt32) {
			let lap = makeLap(index: UInt16(laps.count), records: lapRecords, startTime: lapStartTime, endTime: time)
			laps.append(lap)
			messages.append(.lap(lap))
			lapRecords = []
			lapStartTime = time
		}

		for movingSecond in 0..<movingSeconds {
			let record = state.movingRecord(movingSecond: movingSecond)
			messages.append(.record(record))
			lapRecords.append(record)
			allMovingRecords.append(record)
			state.time += 1

			if movingSecond + 1 == lap2EndMovingSecond {
				closeLap(at: state.time)
			}

			if let pause = pauses.first(where: { $0.afterMovingSecond == movingSecond + 1 }) {
				messages.append(.event(FixtureEvent(timestamp: state.time, eventType: FixtureEvent.stopAll)))
				for pausedSecond in 0..<pause.length {
					messages.append(.record(state.pausedRecord(pausedSecond: pausedSecond, last: record)))
					state.time += 1
					// The 60 s pause has a Lap boundary after 30 s.
					if pause.length == 60, pausedSecond == 29 {
						closeLap(at: state.time)
					}
				}
				messages.append(.event(FixtureEvent(timestamp: state.time, eventType: FixtureEvent.start)))
			}
		}

		messages.append(.event(FixtureEvent(timestamp: state.time, eventType: FixtureEvent.stopAll)))
		let lastRecord = allMovingRecords.last!
		for pausedSecond in 0..<trailingPausedRecords {
			messages.append(.record(state.pausedRecord(pausedSecond: pausedSecond, last: lastRecord)))
			state.time += 1
		}
		closeLap(at: state.time)

		let sessionSummary = makeSummary(records: allMovingRecords, startTime: start, endTime: state.time)
		messages.append(.session(FixtureSession(summary: sessionSummary, numberOfLaps: UInt16(laps.count))))
		messages.append(.activity(FixtureActivity(timestamp: state.time,
												  totalTimerTime: sessionSummary.totalTimerTime,
												  localTimestamp: state.time + 13 * 3600)))
		return SpikeActivityFixture(messages: messages)
	}

	private static func makeLap(index: UInt16, records: [FixtureRecord], startTime: UInt32, endTime: UInt32) -> FixtureLap {
		let positioned = records.filter { $0.positionLat != nil }
		return FixtureLap(messageIndex: index,
						  summary: makeSummary(records: records, startTime: startTime, endTime: endTime),
						  endPositionLat: positioned.last?.positionLat,
						  endPositionLong: positioned.last?.positionLong)
	}

	private static func makeSummary(records: [FixtureRecord], startTime: UInt32, endTime: UInt32) -> FixtureSummary {
		let positioned = records.filter { $0.positionLat != nil }
		let speeds = records.compactMap(\.speed).map(Int.init)
		let heartRates = records.compactMap(\.heartRate).filter { $0 != 0xFF }.map(Int.init)
		let cadences = records.compactMap(\.cadence).map(Int.init)
		let powers = records.compactMap(\.power).filter { $0 != 0xFFFF }.map(Int.init)
		let altitudes = records.compactMap(\.altitude).map(Int.init)
		var ascent = 0
		var descent = 0
		for (previous, next) in zip(altitudes, altitudes.dropFirst()) {
			if next > previous { ascent += next - previous } else { descent += previous - next }
		}
		func average(_ values: [Int]) -> Int { values.isEmpty ? 0 : values.reduce(0, +) / values.count }
		let distances = records.compactMap(\.distance)
		return FixtureSummary(timestamp: endTime,
							  startTime: startTime,
							  startPositionLat: positioned.first?.positionLat,
							  startPositionLong: positioned.first?.positionLong,
							  totalElapsedTime: (endTime - startTime) * 1000,
							  totalTimerTime: UInt32(records.count) * 1000,
							  totalDistance: (distances.last ?? 0) - (distances.first ?? 0),
							  totalCalories: UInt16(records.count / 5),
							  averageSpeed: UInt16(average(speeds)),
							  maximumSpeed: UInt16(speeds.max() ?? 0),
							  averageHeartRate: UInt8(average(heartRates)),
							  maximumHeartRate: UInt8(heartRates.max() ?? 0),
							  averageCadence: UInt8(average(cadences)),
							  maximumCadence: UInt8(cadences.max() ?? 0),
							  averagePower: UInt16(average(powers)),
							  maximumPower: UInt16(powers.max() ?? 0),
							  totalAscent: UInt16(ascent / 5),
							  totalDescent: UInt16(descent / 5))
	}
}

/// The state of the generator while it makes Records.
private struct GeneratorState {
	var time: UInt32
	var distance: UInt32 = 0
	var positionLat: Int32 = -492_570_000 // about -41.29 degrees
	var positionLong: Int32 = 2_097_000_000 // about 175.78 degrees

	mutating func movingRecord(movingSecond second: Int) -> FixtureRecord {
		let phase = Double(second)
		let speed = UInt16(8000 + Int((2000 * sin(phase / 300)).rounded()))
		distance += UInt32(speed / 10)
		positionLat += 50
		positionLong += 80

		var record = FixtureRecord(timestamp: time)
		if (1000..<1010).contains(second) == false {
			record.positionLat = positionLat
			record.positionLong = positionLong
		}
		let altitudeMeters = 50 * sin(phase / 900) - 20 // between -70 m and 30 m
		record.altitude = UInt16(((altitudeMeters + 500) * 5).rounded())
		if second % 97 != 0 {
			record.heartRate = UInt8(130 + Int((25 * sin(phase / 400)).rounded()))
			record.cadence = UInt8(85 + Int((10 * sin(phase / 60)).rounded()))
		}
		if second == 2000 {
			record.heartRate = 0xFF // The invalid value. The field must not be in the canonical form.
		}
		record.distance = distance
		record.speed = speed
		record.power = second == 4321 ? 65_534 : UInt16(200 + Int((80 * sin(phase / 45)).rounded())) // 65534 is the maximum valid value.
		record.grade = Int16((600 * sin(phase / 500)).rounded())
		record.temperature = Int8((5 + 10 * sin(phase / 2000)).rounded()) // between -5 and 15
		record.leftRightBalance = 0x80 | UInt8(50 + Int((3 * sin(phase / 30)).rounded()))
		record.gpsAccuracy = UInt8(3 + second % 7)
		record.verticalSpeed = Int16((400 * cos(phase / 900)).rounded())
		record.leftTorqueEffectiveness = UInt8(150 + second % 40)
		record.rightTorqueEffectiveness = UInt8(145 + second % 45)
		record.leftPedalSmoothness = UInt8(40 + second % 20)
		record.rightPedalSmoothness = UInt8(42 + second % 18)

		if second % 10 == 0 {
			record.developer.radarRanges = (0..<8).map { Int16((second / 10 + $0 * 17) % 200) }
			record.developer.radarSpeeds = (0..<8).map { UInt8((second / 10 + $0 * 5) % 60) }
			record.developer.radarCount = UInt16(second / 100)
		}
		if second % 5 == 0 {
			record.developer.wattsPerKilogram = Float(record.power ?? 0) / 72.5
			record.developer.motorSpeed = UInt16(second % 300)
		}
		return record
	}

	func pausedRecord(pausedSecond: Int, last: FixtureRecord) -> FixtureRecord {
		var record = FixtureRecord(isPaused: true, timestamp: time)
		record.positionLat = last.positionLat
		record.positionLong = last.positionLong
		record.distance = last.distance
		record.speed = 0
		record.power = 0
		record.heartRate = last.heartRate.map { $0 == 0xFF ? 100 : $0 - UInt8(min(pausedSecond, 20)) }
		record.cadence = 0
		if pausedSecond % 4 == 0 {
			record.developer.radarRanges = (0..<8).map { Int16(10 + $0) }
			record.developer.radarSpeeds = (0..<8).map { UInt8(20 + $0) }
			record.developer.radarCount = 1
		}
		if pausedSecond % 3 == 0 {
			record.developer.wattsPerKilogram = 0
			record.developer.motorSpeed = 0
		}
		return record
	}
}
