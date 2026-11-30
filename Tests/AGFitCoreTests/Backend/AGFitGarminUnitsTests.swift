//
//  AGFitGarminUnitsTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import XCTest
import FitnessUnits
import FITSwiftSDK
@testable import AGFitCore

/// Tests the table that maps the Garmin profile units to Foundation units.
final class AGFitGarminUnitsTests: XCTestCase {

	func testTableMapsTheProfileUnitsOfTheTypedFields() {
		let expected: [(String, Unit)] = [
			("s", UnitDuration.seconds),
			("ms", UnitDuration.milliseconds),
			("m", UnitLength.meters),
			("m/s", UnitSpeed.metersPerSecond),
			("semicircles", UnitAngle.degrees),
			("degrees", UnitAngle.degrees),
			("watts", UnitPower.watts),
			("bpm", UnitCadence.beatsPerMinute),
			("rpm", UnitCadence.revolutionsPerMinute),
			("%", UnitPercent.percent),
			("percent", UnitPercent.percent),
			("C", UnitTemperature.celsius),
			("kcal", UnitEnergy.kilocalories),
			("J", UnitEnergy.joules),
			("V", UnitElectricPotentialDifference.volts),
			("kg", UnitMass.kilograms),
		]
		for (units, unit) in expected {
			XCTAssertEqual(AGFitGarminUnits.unit(for: units), unit, units)
		}
		XCTAssertEqual(AGFitGarminUnits.unit(for: "tss")?.symbol, "tss")
		XCTAssertNil(AGFitGarminUnits.unit(for: ""))
		XCTAssertNil(AGFitGarminUnits.unit(for: "kGrit"))
	}

	func testSemicirclesChangeToDegrees() {
		XCTAssertEqual(AGFitGarminUnits.value(2_147_483_648 / 2, profileUnits: "semicircles"), 90, accuracy: 1e-9)
		XCTAssertEqual(AGFitGarminUnits.value(-2_147_483_648 / 4, profileUnits: "semicircles"), -45, accuracy: 1e-9)
		XCTAssertEqual(AGFitGarminUnits.value(12.5, profileUnits: "m"), 12.5)
	}

	/// Each typed field reads a profile field with units that the table knows, in the expected unit type.
	func testProfileUnitsOfTypedFields() {
		let fields: [(mesg: MesgNum, field: UInt8, unit: Unit)] = [
			(.record, RecordMesg.distanceFieldNum, UnitLength.meters),
			(.record, RecordMesg.enhancedSpeedFieldNum, UnitSpeed.metersPerSecond),
			(.record, RecordMesg.enhancedAltitudeFieldNum, UnitLength.meters),
			(.record, RecordMesg.positionLatFieldNum, UnitAngle.degrees),
			(.record, RecordMesg.heartRateFieldNum, UnitCadence.beatsPerMinute),
			(.record, RecordMesg.cadenceFieldNum, UnitCadence.revolutionsPerMinute),
			(.record, RecordMesg.powerFieldNum, UnitPower.watts),
			(.record, RecordMesg.gradeFieldNum, UnitPercent.percent),
			(.record, RecordMesg.temperatureFieldNum, UnitTemperature.celsius),
			(.record, RecordMesg.leftTorqueEffectivenessFieldNum, UnitPercent.percent),
			(.session, SessionMesg.totalTimerTimeFieldNum, UnitDuration.seconds),
			(.session, SessionMesg.totalCaloriesFieldNum, UnitEnergy.kilocalories),
			(.session, SessionMesg.totalWorkFieldNum, UnitEnergy.joules),
			(.session, SessionMesg.timeInHrZoneFieldNum, UnitDuration.seconds),
			(.lap, LapMesg.enhancedAvgSpeedFieldNum, UnitSpeed.metersPerSecond),
			(.deviceInfo, DeviceInfoMesg.batteryVoltageFieldNum, UnitElectricPotentialDifference.volts),
			(.userProfile, UserProfileMesg.weightFieldNum, UnitMass.kilograms),
		]
		for entry in fields {
			let units = Factory.createField(mesgNum: entry.mesg.rawValue, fieldNum: entry.field)?.getUnits() ?? "?"
			XCTAssertEqual(AGFitGarminUnits.unit(for: units), entry.unit, "\(entry.mesg) field \(entry.field): \(units)")
		}
	}
}
