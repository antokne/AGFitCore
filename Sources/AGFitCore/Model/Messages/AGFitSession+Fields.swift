//
//  AGFitSession+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitSession {

	var timestamp: Date? {
		garmin.date(SessionMesg.timestampFieldNum)
	}

	var startTime: Date? {
		garmin.date(SessionMesg.startTimeFieldNum)
	}

	var totalTimerTime: Measurement<UnitDuration>? {
		garmin.measurement(SessionMesg.totalTimerTimeFieldNum)
	}

	var totalElapsedTime: Measurement<UnitDuration>? {
		garmin.measurement(SessionMesg.totalElapsedTimeFieldNum)
	}

	var totalMovingTime: Measurement<UnitDuration>? {
		garmin.measurement(SessionMesg.totalMovingTimeFieldNum)
	}

	var sport: AGFitEnumValue? {
		garmin.enumValue(SessionMesg.sportFieldNum, name: AGFitGarminNames.sport)
	}

	var subSport: AGFitEnumValue? {
		garmin.enumValue(SessionMesg.subSportFieldNum, name: AGFitGarminNames.subSport)
	}

	var totalWork: Measurement<UnitEnergy>? {
		garmin.measurement(SessionMesg.totalWorkFieldNum)
	}

	var averageSpeed: Measurement<UnitSpeed>? {
		garmin.measurement(first: [SessionMesg.enhancedAvgSpeedFieldNum, SessionMesg.avgSpeedFieldNum])
	}

	var maximumSpeed: Measurement<UnitSpeed>? {
		garmin.measurement(first: [SessionMesg.enhancedMaxSpeedFieldNum, SessionMesg.maxSpeedFieldNum])
	}

	var averageCadence: Measurement<UnitCadence>? {
		garmin.measurement(SessionMesg.avgCadenceFieldNum)
	}

	var maximumCadence: Measurement<UnitCadence>? {
		garmin.measurement(SessionMesg.maxCadenceFieldNum)
	}

	var averageHeartRate: Measurement<UnitCadence>? {
		garmin.measurement(SessionMesg.avgHeartRateFieldNum)
	}

	var maximumHeartRate: Measurement<UnitCadence>? {
		garmin.measurement(SessionMesg.maxHeartRateFieldNum)
	}

	var averagePower: Measurement<UnitPower>? {
		garmin.measurement(SessionMesg.avgPowerFieldNum)
	}

	var maximumPower: Measurement<UnitPower>? {
		garmin.measurement(SessionMesg.maxPowerFieldNum)
	}

	var normalizedPower: Measurement<UnitPower>? {
		garmin.measurement(SessionMesg.normalizedPowerFieldNum)
	}

	var leftRightBalancePercent: UInt16? {
		garmin.integer(SessionMesg.leftRightBalanceFieldNum, as: UInt16.self).map { $0 & 0x3FFF }
	}

	var totalAscent: Measurement<UnitLength>? {
		garmin.measurement(SessionMesg.totalAscentFieldNum)
	}

	var totalDescent: Measurement<UnitLength>? {
		garmin.measurement(SessionMesg.totalDescentFieldNum)
	}

	var minimumAltitude: Measurement<UnitLength>? {
		garmin.measurement(first: [SessionMesg.enhancedMinAltitudeFieldNum, SessionMesg.minAltitudeFieldNum])
	}

	var maximumAltitude: Measurement<UnitLength>? {
		garmin.measurement(first: [SessionMesg.enhancedMaxAltitudeFieldNum, SessionMesg.maxAltitudeFieldNum])
	}

	var maximumPositiveGrade: Measurement<UnitPercent>? {
		garmin.measurement(SessionMesg.maxPosGradeFieldNum)
	}

	var maximumNegitiveGrade: Measurement<UnitPercent>? {
		garmin.measurement(SessionMesg.maxNegGradeFieldNum)
	}

	var averageTemperature: Measurement<UnitTemperature>? {
		garmin.measurement(SessionMesg.avgTemperatureFieldNum)
	}

	var maximumTemperature: Measurement<UnitTemperature>? {
		garmin.measurement(SessionMesg.maxTemperatureFieldNum)
	}

	var eventType: AGFitEnumValue? {
		garmin.enumValue(SessionMesg.eventTypeFieldNum, name: AGFitGarminNames.eventType)
	}

	var timeInPowerZone: [Measurement<UnitDuration>] {
		garmin.measurements(SessionMesg.timeInPowerZoneFieldNum) ?? []
	}

	var timeInHrZone: [Measurement<UnitDuration>] {
		garmin.measurements(SessionMesg.timeInHrZoneFieldNum) ?? []
	}

	var trainingStressScore: Measurement<UnitCount>? {
		garmin.measurement(SessionMesg.trainingStressScoreFieldNum)
	}

	var intensityFactor: Measurement<UnitCount>? {
		garmin.measurement(SessionMesg.intensityFactorFieldNum, unit: AGFitGarminUnits.intensityFactor)
	}

	var thresholdPower: Measurement<UnitPower>? {
		garmin.measurement(SessionMesg.thresholdPowerFieldNum)
	}
}

extension AGFitSession {

	var totalCalories: Measurement<UnitEnergy>? {
		garmin.measurement(SessionMesg.totalCaloriesFieldNum)
	}

	var totalDistance: Measurement<UnitLength>? {
		garmin.measurement(SessionMesg.totalDistanceFieldNum)
	}
}
