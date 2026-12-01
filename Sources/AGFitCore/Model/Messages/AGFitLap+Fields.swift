//
//  AGFitLap+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitLap {

	var timestamp: Date? {
		garmin.date(LapMesg.timestampFieldNum)
	}

	var startTime: Date? {
		garmin.date(LapMesg.startTimeFieldNum)
	}

	var totalTimerTime: Measurement<UnitDuration>? {
		garmin.measurement(LapMesg.totalTimerTimeFieldNum)
	}

	var totalElapsedTime: Measurement<UnitDuration>? {
		garmin.measurement(LapMesg.totalElapsedTimeFieldNum)
	}

	var totalMovingTime: Measurement<UnitDuration>? {
		garmin.measurement(LapMesg.totalMovingTimeFieldNum)
	}

	var sport: AGFitEnumValue? {
		garmin.enumValue(LapMesg.sportFieldNum, name: AGFitGarminNames.sport)
	}

	var subSport: AGFitEnumValue? {
		garmin.enumValue(LapMesg.subSportFieldNum, name: AGFitGarminNames.subSport)
	}

	var totalWork: Measurement<UnitEnergy>? {
		garmin.measurement(LapMesg.totalWorkFieldNum)
	}

	var averageSpeed: Measurement<UnitSpeed>? {
		garmin.measurement(first: [LapMesg.enhancedAvgSpeedFieldNum, LapMesg.avgSpeedFieldNum])
	}

	var maximumSpeed: Measurement<UnitSpeed>? {
		garmin.measurement(first: [LapMesg.enhancedMaxSpeedFieldNum, LapMesg.maxSpeedFieldNum])
	}

	var averageCadence: Measurement<UnitCadence>? {
		garmin.measurement(LapMesg.avgCadenceFieldNum)
	}

	var maximumCadence: Measurement<UnitCadence>? {
		garmin.measurement(LapMesg.maxCadenceFieldNum)
	}

	var averageHeartRate: Measurement<UnitCadence>? {
		garmin.measurement(LapMesg.avgHeartRateFieldNum)
	}

	var maximumHeartRate: Measurement<UnitCadence>? {
		garmin.measurement(LapMesg.maxHeartRateFieldNum)
	}

	var averagePower: Measurement<UnitPower>? {
		garmin.measurement(LapMesg.avgPowerFieldNum)
	}

	var maximumPower: Measurement<UnitPower>? {
		garmin.measurement(LapMesg.maxPowerFieldNum)
	}

	var normalizedPower: Measurement<UnitPower>? {
		garmin.measurement(LapMesg.normalizedPowerFieldNum)
	}

	var leftRightBalancePercent: UInt16? {
		garmin.integer(LapMesg.leftRightBalanceFieldNum, as: UInt16.self).map { $0 & 0x3FFF }
	}

	var totalAscent: Measurement<UnitLength>? {
		garmin.measurement(LapMesg.totalAscentFieldNum)
	}

	var totalDescent: Measurement<UnitLength>? {
		garmin.measurement(LapMesg.totalDescentFieldNum)
	}

	var minimumAltitude: Measurement<UnitLength>? {
		garmin.measurement(first: [LapMesg.enhancedMinAltitudeFieldNum, LapMesg.minAltitudeFieldNum])
	}

	var maximumAltitude: Measurement<UnitLength>? {
		garmin.measurement(first: [LapMesg.enhancedMaxAltitudeFieldNum, LapMesg.maxAltitudeFieldNum])
	}

	var maximumPositiveGrade: Measurement<UnitPercent>? {
		garmin.measurement(LapMesg.maxPosGradeFieldNum)
	}

	var maximumNegitiveGrade: Measurement<UnitPercent>? {
		garmin.measurement(LapMesg.maxNegGradeFieldNum)
	}

	var averageTemperature: Measurement<UnitTemperature>? {
		garmin.measurement(LapMesg.avgTemperatureFieldNum)
	}

	var maximumTemperature: Measurement<UnitTemperature>? {
		garmin.measurement(LapMesg.maxTemperatureFieldNum)
	}

	var eventType: AGFitEnumValue? {
		garmin.enumValue(LapMesg.eventTypeFieldNum, name: AGFitGarminNames.eventType)
	}

	var timeInPowerZone: [Measurement<UnitDuration>] {
		garmin.measurements(LapMesg.timeInPowerZoneFieldNum) ?? []
	}

	var timeInHrZone: [Measurement<UnitDuration>] {
		garmin.measurements(LapMesg.timeInHrZoneFieldNum) ?? []
	}
}
