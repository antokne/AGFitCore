//
//  AGFitLap+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitLap {

	var timestamp: Date? {
		lap?.timeStamp?.recordDate ?? garmin?.date(LapMesg.timestampFieldNum)
	}

	var startTime: Date? {
		lap?.startTime?.recordDate ?? garmin?.date(LapMesg.startTimeFieldNum)
	}

	var totalTimerTime: Measurement<UnitDuration>? {
		lap?.totalTimerTime ?? garmin?.measurement(LapMesg.totalTimerTimeFieldNum)
	}

	var totalElapsedTime: Measurement<UnitDuration>? {
		lap?.totalElapsedTime ?? garmin?.measurement(LapMesg.totalElapsedTimeFieldNum)
	}

	var totalMovingTime: Measurement<UnitDuration>? {
		lap?.totalMovingTime ?? garmin?.measurement(LapMesg.totalMovingTimeFieldNum)
	}

	var sport: AGFitEnumValue? {
		lap?.sport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(LapMesg.sportFieldNum, name: AGFitGarminNames.sport)
	}

	var subSport: AGFitEnumValue? {
		lap?.subSport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(LapMesg.subSportFieldNum, name: AGFitGarminNames.subSport)
	}

	var totalWork: Measurement<UnitEnergy>? {
		lap?.totalWork ?? garmin?.measurement(LapMesg.totalWorkFieldNum)
	}

	var averageSpeed: Measurement<UnitSpeed>? {
		lap?.averageSpeed ?? garmin?.measurement(first: [LapMesg.enhancedAvgSpeedFieldNum, LapMesg.avgSpeedFieldNum])
	}

	var maximumSpeed: Measurement<UnitSpeed>? {
		lap?.maximumSpeed ?? garmin?.measurement(first: [LapMesg.enhancedMaxSpeedFieldNum, LapMesg.maxSpeedFieldNum])
	}

	var averageCadence: Measurement<UnitCadence>? {
		lap?.averageCadence ?? garmin?.measurement(LapMesg.avgCadenceFieldNum)
	}

	var maximumCadence: Measurement<UnitCadence>? {
		lap?.maximumCadence ?? garmin?.measurement(LapMesg.maxCadenceFieldNum)
	}

	var averageHeartRate: Measurement<UnitCadence>? {
		lap?.averageHeartRate ?? garmin?.measurement(LapMesg.avgHeartRateFieldNum)
	}

	var maximumHeartRate: Measurement<UnitCadence>? {
		lap?.maximumHeartRate ?? garmin?.measurement(LapMesg.maxHeartRateFieldNum)
	}

	var averagePower: Measurement<UnitPower>? {
		lap?.averagePower ?? garmin?.measurement(LapMesg.avgPowerFieldNum)
	}

	var maximumPower: Measurement<UnitPower>? {
		lap?.maximumPower ?? garmin?.measurement(LapMesg.maxPowerFieldNum)
	}

	var normalizedPower: Measurement<UnitPower>? {
		lap?.normalizedPower ?? garmin?.measurement(LapMesg.normalizedPowerFieldNum)
	}

	var leftRightBalancePercent: UInt16? {
		lap?.leftRightBalance?.percentContribution ?? garmin?.integer(LapMesg.leftRightBalanceFieldNum, as: UInt16.self).map { $0 & 0x3FFF }
	}

	var totalAscent: Measurement<UnitLength>? {
		lap?.totalAscent ?? garmin?.measurement(LapMesg.totalAscentFieldNum)
	}

	var totalDescent: Measurement<UnitLength>? {
		lap?.totalDescent ?? garmin?.measurement(LapMesg.totalDescentFieldNum)
	}

	var minimumAltitude: Measurement<UnitLength>? {
		lap?.minimumAltitude ?? garmin?.measurement(first: [LapMesg.enhancedMinAltitudeFieldNum, LapMesg.minAltitudeFieldNum])
	}

	var maximumAltitude: Measurement<UnitLength>? {
		lap?.maximumAltitude ?? garmin?.measurement(first: [LapMesg.enhancedMaxAltitudeFieldNum, LapMesg.maxAltitudeFieldNum])
	}

	var maximumPositiveGrade: Measurement<UnitPercent>? {
		lap?.maximumPositiveGrade ?? garmin?.measurement(LapMesg.maxPosGradeFieldNum)
	}

	var maximumNegitiveGrade: Measurement<UnitPercent>? {
		lap?.maximumNegitiveGrade ?? garmin?.measurement(LapMesg.maxNegGradeFieldNum)
	}

	var averageTemperature: Measurement<UnitTemperature>? {
		lap?.averageTemperature ?? garmin?.measurement(LapMesg.avgTemperatureFieldNum)
	}

	var maximumTemperature: Measurement<UnitTemperature>? {
		lap?.maximumTemperature ?? garmin?.measurement(LapMesg.maxTemperatureFieldNum)
	}

	var eventType: AGFitEnumValue? {
		lap?.eventType.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.name) } ?? garmin?.enumValue(LapMesg.eventTypeFieldNum, name: AGFitGarminNames.eventType)
	}

	var timeInPowerZone: [Measurement<UnitDuration>] {
		lap?.timeInPowerZone ?? garmin?.measurements(LapMesg.timeInPowerZoneFieldNum) ?? []
	}

	var timeInHrZone: [Measurement<UnitDuration>] {
		lap?.timeInHrZone ?? garmin?.measurements(LapMesg.timeInHrZoneFieldNum) ?? []
	}
}
