//
//  AGFitSession+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitSession {

	var timestamp: Date? {
		session?.timeStamp?.recordDate ?? garmin?.date(SessionMesg.timestampFieldNum)
	}

	var startTime: Date? {
		session?.startTime?.recordDate ?? garmin?.date(SessionMesg.startTimeFieldNum)
	}

	var totalTimerTime: Measurement<UnitDuration>? {
		session?.totalTimerTime ?? garmin?.measurement(SessionMesg.totalTimerTimeFieldNum)
	}

	var totalElapsedTime: Measurement<UnitDuration>? {
		session?.totalElapsedTime ?? garmin?.measurement(SessionMesg.totalElapsedTimeFieldNum)
	}

	var totalMovingTime: Measurement<UnitDuration>? {
		session?.totalMovingTime ?? garmin?.measurement(SessionMesg.totalMovingTimeFieldNum)
	}

	var sport: AGFitEnumValue? {
		session?.sport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(SessionMesg.sportFieldNum, name: AGFitGarminNames.sport)
	}

	var subSport: AGFitEnumValue? {
		session?.subSport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(SessionMesg.subSportFieldNum, name: AGFitGarminNames.subSport)
	}

	var totalWork: Measurement<UnitEnergy>? {
		session?.totalWork ?? garmin?.measurement(SessionMesg.totalWorkFieldNum)
	}

	var averageSpeed: Measurement<UnitSpeed>? {
		session?.averageSpeed ?? garmin?.measurement(first: [SessionMesg.enhancedAvgSpeedFieldNum, SessionMesg.avgSpeedFieldNum])
	}

	var maximumSpeed: Measurement<UnitSpeed>? {
		session?.maximumSpeed ?? garmin?.measurement(first: [SessionMesg.enhancedMaxSpeedFieldNum, SessionMesg.maxSpeedFieldNum])
	}

	var averageCadence: Measurement<UnitCadence>? {
		session?.averageCadence ?? garmin?.measurement(SessionMesg.avgCadenceFieldNum)
	}

	var maximumCadence: Measurement<UnitCadence>? {
		session?.maximumCadence ?? garmin?.measurement(SessionMesg.maxCadenceFieldNum)
	}

	var averageHeartRate: Measurement<UnitCadence>? {
		session?.averageHeartRate ?? garmin?.measurement(SessionMesg.avgHeartRateFieldNum)
	}

	var maximumHeartRate: Measurement<UnitCadence>? {
		session?.maximumHeartRate ?? garmin?.measurement(SessionMesg.maxHeartRateFieldNum)
	}

	var averagePower: Measurement<UnitPower>? {
		session?.averagePower ?? garmin?.measurement(SessionMesg.avgPowerFieldNum)
	}

	var maximumPower: Measurement<UnitPower>? {
		session?.maximumPower ?? garmin?.measurement(SessionMesg.maxPowerFieldNum)
	}

	var normalizedPower: Measurement<UnitPower>? {
		session?.normalizedPower ?? garmin?.measurement(SessionMesg.normalizedPowerFieldNum)
	}

	var leftRightBalancePercent: UInt16? {
		session?.leftRightBalance?.percentContribution ?? garmin?.integer(SessionMesg.leftRightBalanceFieldNum, as: UInt16.self).map { $0 & 0x3FFF }
	}

	var totalAscent: Measurement<UnitLength>? {
		session?.totalAscent ?? garmin?.measurement(SessionMesg.totalAscentFieldNum)
	}

	var totalDescent: Measurement<UnitLength>? {
		session?.totalDescent ?? garmin?.measurement(SessionMesg.totalDescentFieldNum)
	}

	var minimumAltitude: Measurement<UnitLength>? {
		session?.minimumAltitude ?? garmin?.measurement(first: [SessionMesg.enhancedMinAltitudeFieldNum, SessionMesg.minAltitudeFieldNum])
	}

	var maximumAltitude: Measurement<UnitLength>? {
		session?.maximumAltitude ?? garmin?.measurement(first: [SessionMesg.enhancedMaxAltitudeFieldNum, SessionMesg.maxAltitudeFieldNum])
	}

	var maximumPositiveGrade: Measurement<UnitPercent>? {
		session?.maximumPositiveGrade ?? garmin?.measurement(SessionMesg.maxPosGradeFieldNum)
	}

	var maximumNegitiveGrade: Measurement<UnitPercent>? {
		session?.maximumNegitiveGrade ?? garmin?.measurement(SessionMesg.maxNegGradeFieldNum)
	}

	var averageTemperature: Measurement<UnitTemperature>? {
		session?.averageTemperature ?? garmin?.measurement(SessionMesg.avgTemperatureFieldNum)
	}

	var maximumTemperature: Measurement<UnitTemperature>? {
		session?.maximumTemperature ?? garmin?.measurement(SessionMesg.maxTemperatureFieldNum)
	}

	var eventType: AGFitEnumValue? {
		session?.eventType.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.name) } ?? garmin?.enumValue(SessionMesg.eventTypeFieldNum, name: AGFitGarminNames.eventType)
	}

	var timeInPowerZone: [Measurement<UnitDuration>] {
		session?.timeInPowerZone ?? garmin?.measurements(SessionMesg.timeInPowerZoneFieldNum) ?? []
	}

	var timeInHrZone: [Measurement<UnitDuration>] {
		session?.timeInHrZone ?? garmin?.measurements(SessionMesg.timeInHrZoneFieldNum) ?? []
	}

	var trainingStressScore: Measurement<UnitCount>? {
		session?.trainingStressScore ?? garmin?.measurement(SessionMesg.trainingStressScoreFieldNum)
	}

	var intensityFactor: Measurement<UnitCount>? {
		session?.intensityFactor ?? garmin?.measurement(SessionMesg.intensityFactorFieldNum, unit: AGFitGarminUnits.intensityFactor)
	}

	var thresholdPower: Measurement<UnitPower>? {
		session?.thresholdPower ?? garmin?.measurement(SessionMesg.thresholdPowerFieldNum)
	}
}

extension AGFitSession {

	var totalCalories: Measurement<UnitEnergy>? {
		session?.totalCalories ?? garmin?.measurement(SessionMesg.totalCaloriesFieldNum)
	}

	var totalDistance: Measurement<UnitLength>? {
		session?.totalDistance ?? garmin?.measurement(SessionMesg.totalDistanceFieldNum)
	}
}
