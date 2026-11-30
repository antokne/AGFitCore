//
//  AGFitSegmentLap+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitSegmentLap {

	var timestamp: Date? {
		segmentLap?.timeStamp?.recordDate ?? garmin?.date(SegmentLapMesg.timestampFieldNum)
	}

	var startTime: Date? {
		segmentLap?.startTime?.recordDate ?? garmin?.date(SegmentLapMesg.startTimeFieldNum)
	}

	var totalTimerTime: Measurement<UnitDuration>? {
		segmentLap?.totalTimerTime ?? garmin?.measurement(SegmentLapMesg.totalTimerTimeFieldNum)
	}

	var totalElapsedTime: Measurement<UnitDuration>? {
		segmentLap?.totalElapsedTime ?? garmin?.measurement(SegmentLapMesg.totalElapsedTimeFieldNum)
	}

	var totalMovingTime: Measurement<UnitDuration>? {
		segmentLap?.totalMovingTime ?? garmin?.measurement(SegmentLapMesg.totalMovingTimeFieldNum)
	}

	var sport: AGFitEnumValue? {
		segmentLap?.sport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(SegmentLapMesg.sportFieldNum, name: AGFitGarminNames.sport)
	}

	var subSport: AGFitEnumValue? {
		segmentLap?.subSport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(SegmentLapMesg.subSportFieldNum, name: AGFitGarminNames.subSport)
	}

	var totalWork: Measurement<UnitEnergy>? {
		segmentLap?.totalWork ?? garmin?.measurement(SegmentLapMesg.totalWorkFieldNum)
	}

	var averageSpeed: Measurement<UnitSpeed>? {
		segmentLap?.averageSpeed ?? garmin?.measurement(SegmentLapMesg.avgSpeedFieldNum)
	}

	var maximumSpeed: Measurement<UnitSpeed>? {
		segmentLap?.maximumSpeed ?? garmin?.measurement(SegmentLapMesg.maxSpeedFieldNum)
	}

	var averageCadence: Measurement<UnitCadence>? {
		segmentLap?.averageCadence ?? garmin?.measurement(SegmentLapMesg.avgCadenceFieldNum)
	}

	var maximumCadence: Measurement<UnitCadence>? {
		segmentLap?.maximumCadence ?? garmin?.measurement(SegmentLapMesg.maxCadenceFieldNum)
	}

	var averageHeartRate: Measurement<UnitCadence>? {
		segmentLap?.averageHeartRate ?? garmin?.measurement(SegmentLapMesg.avgHeartRateFieldNum)
	}

	var maximumHeartRate: Measurement<UnitCadence>? {
		segmentLap?.maximumHeartRate ?? garmin?.measurement(SegmentLapMesg.maxHeartRateFieldNum)
	}

	var averagePower: Measurement<UnitPower>? {
		segmentLap?.averagePower ?? garmin?.measurement(SegmentLapMesg.avgPowerFieldNum)
	}

	var maximumPower: Measurement<UnitPower>? {
		segmentLap?.maximumPower ?? garmin?.measurement(SegmentLapMesg.maxPowerFieldNum)
	}

	var normalizedPower: Measurement<UnitPower>? {
		segmentLap?.normalizedPower ?? garmin?.measurement(SegmentLapMesg.normalizedPowerFieldNum)
	}

	var leftRightBalancePercent: UInt16? {
		segmentLap?.leftRightBalance?.percentContribution ?? garmin?.integer(SegmentLapMesg.leftRightBalanceFieldNum, as: UInt16.self).map { $0 & 0x3FFF }
	}

	var totalAscent: Measurement<UnitLength>? {
		segmentLap?.totalAscent ?? garmin?.measurement(SegmentLapMesg.totalAscentFieldNum)
	}

	var totalDescent: Measurement<UnitLength>? {
		segmentLap?.totalDescent ?? garmin?.measurement(SegmentLapMesg.totalDescentFieldNum)
	}

	var minimumAltitude: Measurement<UnitLength>? {
		segmentLap?.minimumAltitude ?? garmin?.measurement(first: [SegmentLapMesg.enhancedMinAltitudeFieldNum, SegmentLapMesg.minAltitudeFieldNum])
	}

	var maximumAltitude: Measurement<UnitLength>? {
		segmentLap?.maximumAltitude ?? garmin?.measurement(first: [SegmentLapMesg.enhancedMaxAltitudeFieldNum, SegmentLapMesg.maxAltitudeFieldNum])
	}

	var maximumPositiveGrade: Measurement<UnitPercent>? {
		segmentLap?.maximumPositiveGrade ?? garmin?.measurement(SegmentLapMesg.maxPosGradeFieldNum)
	}

	var maximumNegitiveGrade: Measurement<UnitPercent>? {
		segmentLap?.maximumNegitiveGrade ?? garmin?.measurement(SegmentLapMesg.maxNegGradeFieldNum)
	}

	var averageTemperature: Measurement<UnitTemperature>? {
		segmentLap?.averageTemperature ?? garmin?.measurement(SegmentLapMesg.avgTemperatureFieldNum)
	}

	var maximumTemperature: Measurement<UnitTemperature>? {
		segmentLap?.maximumTemperature ?? garmin?.measurement(SegmentLapMesg.maxTemperatureFieldNum)
	}

	var eventType: AGFitEnumValue? {
		segmentLap?.eventType.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.name) } ?? garmin?.enumValue(SegmentLapMesg.eventTypeFieldNum, name: AGFitGarminNames.eventType)
	}

	var totalDistance: Measurement<UnitLength>? {
		segmentLap?.totalDistance ?? garmin?.measurement(SegmentLapMesg.totalDistanceFieldNum)
	}

	var name: String? {
		segmentLap?.name ?? garmin?.string(SegmentLapMesg.nameFieldNum)
	}

	var uuid: String? {
		segmentLap?.uuid ?? garmin?.string(SegmentLapMesg.uuidFieldNum)
	}
}
