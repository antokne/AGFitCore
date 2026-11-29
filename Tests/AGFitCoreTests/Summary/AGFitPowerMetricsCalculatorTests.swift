//
//  AGFitPowerMetricsCalculatorTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 28/11/26.
//

import XCTest
import FitDataProtocol
@testable import AGFitCore

final class AGFitPowerMetricsCalculatorTests: XCTestCase {

	private let calculator = AGFitPowerMetricsCalculator()

	/// TrainingPeaks example: 400 W for 70 s, 600 W for 30 s, 400 W for 20 s. Average 450 W, NP 478 W.
	func testNormalizedPowerMatchesTrainingPeaksExample() throws {
		let powers = Array(repeating: 400.0, count: 70) + Array(repeating: 600.0, count: 30) + Array(repeating: 400.0, count: 20)
		XCTAssertEqual(powers.reduce(0, +) / Double(powers.count), 450)
		let normalizedPower = try XCTUnwrap(calculator.normalizedPower(powers: powers))
		XCTAssertEqual(normalizedPower.rounded(), 478)
	}

	func testNormalizedPowerOfSteadyPowerIsAveragePower() throws {
		let normalizedPower = try XCTUnwrap(calculator.normalizedPower(powers: Array(repeating: 250, count: 120)))
		XCTAssertEqual(normalizedPower, 250, accuracy: 0.0001)
	}

	func testNormalizedPowerNeedsThirtySamples() {
		XCTAssertNil(calculator.normalizedPower(powers: Array(repeating: 250, count: 29)))
		XCTAssertNotNil(calculator.normalizedPower(powers: Array(repeating: 250, count: 30)))
	}

	func testNormalizedPowerFromRecordsCountsMissingPowerAsZero() throws {
		var records = (0..<60).map { _ in RecordMessage(power: Measurement(value: 200, unit: UnitPower.watts)) }
		records.append(contentsOf: (0..<60).map { _ in RecordMessage() })
		let withGaps = try XCTUnwrap(calculator.normalizedPower(records: records.map(AGFitRecord.init)))
		let explicitZeros = try XCTUnwrap(calculator.normalizedPower(powers: Array(repeating: 200, count: 60) + Array(repeating: 0, count: 60)))
		XCTAssertEqual(withGaps, explicitZeros, accuracy: 0.0001)
		XCTAssertNil(calculator.normalizedPower(records: (0..<60).map { _ in AGFitRecord(RecordMessage()) }))
	}

	/// Page example: FTP 250 W, NP 225 W, 90 minutes. IF 0.90, TSS 121.5.
	func testIntensityFactorAndTrainingStressScoreMatchExample() throws {
		let intensityFactor = try XCTUnwrap(calculator.intensityFactor(normalizedPower: 225, ftp: 250))
		XCTAssertEqual(intensityFactor, 0.9, accuracy: 0.0001)
		let tss = try XCTUnwrap(calculator.trainingStressScore(normalizedPower: 225, intensityFactor: intensityFactor, duration: 90 * 60, ftp: 250))
		XCTAssertEqual(tss, 121.5, accuracy: 0.0001)
	}

	func testOneHourAtFtpIsHundredTss() throws {
		let tss = try XCTUnwrap(calculator.trainingStressScore(normalizedPower: 275, intensityFactor: 1, duration: 3_600, ftp: 275))
		XCTAssertEqual(tss, 100, accuracy: 0.0001)
	}

	func testZeroFtpGivesNil() {
		XCTAssertNil(calculator.intensityFactor(normalizedPower: 200, ftp: 0))
		XCTAssertNil(calculator.trainingStressScore(normalizedPower: 200, intensityFactor: 1, duration: 60, ftp: 0))
	}

	func testVariabilityIndex() throws {
		XCTAssertEqual(try XCTUnwrap(calculator.variabilityIndex(normalizedPower: 478, averagePower: 450)), 478.0 / 450.0, accuracy: 0.0001)
		XCTAssertNil(calculator.variabilityIndex(normalizedPower: 200, averagePower: 0))
	}

	func testTotalWorkIsSumOfPowerPerSecond() throws {
		let records = [100.0, 200.0, 300.0].map { RecordMessage(power: Measurement(value: $0, unit: UnitPower.watts)) } + [RecordMessage()]
		XCTAssertEqual(calculator.totalWork(records: records.map(AGFitRecord.init)), 600)
		XCTAssertNil(calculator.totalWork(records: [AGFitRecord(RecordMessage())]))
	}

	func testCaloriesNeedProfileAndHeartRate() {
		let records = (0..<60).map { _ in RecordMessage(heartRate: 150) }
		XCTAssertNil(calculator.calories(records: records.map(AGFitRecord.init), profile: nil))
		let profile = AGFitProfile(age: 40, weightKg: 75, sex: .male)
		XCTAssertNil(calculator.calories(records: [AGFitRecord(RecordMessage())], profile: profile))
	}

	func testKeytelCaloriesForOneMinute() throws {
		let records = (0..<60).map { _ in RecordMessage(heartRate: 150) }

		let male = AGFitProfile(age: 40, weightKg: 75, sex: .male)
		let expectedMale = (-55.0969 + 0.6309 * 150 + 0.1988 * 75 + 0.2017 * 40) / 4.184
		XCTAssertEqual(try XCTUnwrap(calculator.calories(records: records.map(AGFitRecord.init), profile: male)), expectedMale, accuracy: 0.0001)

		let female = AGFitProfile(age: 40, weightKg: 60, sex: .female)
		let expectedFemale = (-20.4022 + 0.4472 * 150 - 0.1263 * 60 + 0.074 * 40) / 4.184
		XCTAssertEqual(try XCTUnwrap(calculator.calories(records: records.map(AGFitRecord.init), profile: female)), expectedFemale, accuracy: 0.0001)
	}

	func testKeytelNegativeValueCountsAsZero() throws {
		let records = (0..<60).map { _ in RecordMessage(heartRate: 40) }
		let profile = AGFitProfile(age: 20, weightKg: 50, sex: .male)
		XCTAssertEqual(calculator.calories(records: records.map(AGFitRecord.init), profile: profile), 0)
	}

	func testAscentAndDescent() throws {
		let altitudes = [100.0, 105.0, 103.0, 110.0, 108.0]
		let records = altitudes.map { RecordMessage(altitude: Measurement(value: $0, unit: UnitLength.meters)) }
		let result = try XCTUnwrap(calculator.ascentAndDescent(records: records.map(AGFitRecord.init)))
		XCTAssertEqual(result.ascent, 12, accuracy: 0.001)
		XCTAssertEqual(result.descent, 4, accuracy: 0.001)
		XCTAssertNil(calculator.ascentAndDescent(records: [AGFitRecord(records[0])]))
	}

	func testAscentThresholdIgnoresSmallChanges() throws {
		let altitudes = [100.0, 100.6, 100.2, 100.8, 101.6]
		let records = altitudes.map { RecordMessage(altitude: Measurement(value: $0, unit: UnitLength.meters)) }

		// 1.4 m: only the change from 100 to 101.6 counts.
		let filtered = try XCTUnwrap(calculator.ascentAndDescent(records: records.map(AGFitRecord.init), threshold: 1.4))
		XCTAssertEqual(filtered.ascent, 1.6, accuracy: 0.001)
		XCTAssertEqual(filtered.descent, 0, accuracy: 0.001)

		// 0 m: every change counts.
		let raw = try XCTUnwrap(calculator.ascentAndDescent(records: records.map(AGFitRecord.init), threshold: 0))
		XCTAssertEqual(raw.ascent, 2.0, accuracy: 0.001)
		XCTAssertEqual(raw.descent, 0.4, accuracy: 0.001)

		XCTAssertEqual(AGFitPowerMetricsCalculator.defaultAltitudeThreshold, 1.5)
	}

	func testAscentThresholdCountsAChangeEqualToTheThreshold() throws {
		// 0.2 m steps, like a barometric altimeter. 555.8 -> 557.2 is a change of 1.4 m (it can be 1.3999999 as a Double).
		let altitudes = [555.8, 556.0, 556.4, 556.8, 557.2]
		let records = altitudes.map { RecordMessage(altitude: Measurement(value: $0, unit: UnitLength.meters)) }
		let result = try XCTUnwrap(calculator.ascentAndDescent(records: records.map(AGFitRecord.init), threshold: 1.4))
		XCTAssertEqual(result.ascent, 1.4, accuracy: 0.001)
	}
}
