//
//  AGFitSegmentLap+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitSegmentLap {

	var timestamp: Date? {
		garmin.date(SegmentLapMesg.timestampFieldNum)
	}

	var startTime: Date? {
		garmin.date(SegmentLapMesg.startTimeFieldNum)
	}

	var totalTimerTime: Measurement<UnitDuration>? {
		garmin.measurement(SegmentLapMesg.totalTimerTimeFieldNum)
	}

	var totalElapsedTime: Measurement<UnitDuration>? {
		garmin.measurement(SegmentLapMesg.totalElapsedTimeFieldNum)
	}

	var totalMovingTime: Measurement<UnitDuration>? {
		garmin.measurement(SegmentLapMesg.totalMovingTimeFieldNum)
	}

	var sport: AGFitEnumValue? {
		garmin.enumValue(SegmentLapMesg.sportFieldNum, name: AGFitGarminNames.sport)
	}

	var subSport: AGFitEnumValue? {
		garmin.enumValue(SegmentLapMesg.subSportFieldNum, name: AGFitGarminNames.subSport)
	}

	var totalWork: Measurement<UnitEnergy>? {
		garmin.measurement(SegmentLapMesg.totalWorkFieldNum)
	}

	var averageSpeed: Measurement<UnitSpeed>? {
		garmin.measurement(SegmentLapMesg.avgSpeedFieldNum)
	}

	var maximumSpeed: Measurement<UnitSpeed>? {
		garmin.measurement(SegmentLapMesg.maxSpeedFieldNum)
	}

	var averageCadence: Measurement<UnitCadence>? {
		garmin.measurement(SegmentLapMesg.avgCadenceFieldNum)
	}

	var maximumCadence: Measurement<UnitCadence>? {
		garmin.measurement(SegmentLapMesg.maxCadenceFieldNum)
	}

	var averageHeartRate: Measurement<UnitCadence>? {
		garmin.measurement(SegmentLapMesg.avgHeartRateFieldNum)
	}

	var maximumHeartRate: Measurement<UnitCadence>? {
		garmin.measurement(SegmentLapMesg.maxHeartRateFieldNum)
	}

	var averagePower: Measurement<UnitPower>? {
		garmin.measurement(SegmentLapMesg.avgPowerFieldNum)
	}

	var maximumPower: Measurement<UnitPower>? {
		garmin.measurement(SegmentLapMesg.maxPowerFieldNum)
	}

	var normalizedPower: Measurement<UnitPower>? {
		garmin.measurement(SegmentLapMesg.normalizedPowerFieldNum)
	}

	var leftRightBalancePercent: UInt16? {
		garmin.integer(SegmentLapMesg.leftRightBalanceFieldNum, as: UInt16.self).map { $0 & 0x3FFF }
	}

	var totalAscent: Measurement<UnitLength>? {
		garmin.measurement(SegmentLapMesg.totalAscentFieldNum)
	}

	var totalDescent: Measurement<UnitLength>? {
		garmin.measurement(SegmentLapMesg.totalDescentFieldNum)
	}

	var minimumAltitude: Measurement<UnitLength>? {
		garmin.measurement(first: [SegmentLapMesg.enhancedMinAltitudeFieldNum, SegmentLapMesg.minAltitudeFieldNum])
	}

	var maximumAltitude: Measurement<UnitLength>? {
		garmin.measurement(first: [SegmentLapMesg.enhancedMaxAltitudeFieldNum, SegmentLapMesg.maxAltitudeFieldNum])
	}

	var maximumPositiveGrade: Measurement<UnitPercent>? {
		garmin.measurement(SegmentLapMesg.maxPosGradeFieldNum)
	}

	var maximumNegitiveGrade: Measurement<UnitPercent>? {
		garmin.measurement(SegmentLapMesg.maxNegGradeFieldNum)
	}

	var averageTemperature: Measurement<UnitTemperature>? {
		garmin.measurement(SegmentLapMesg.avgTemperatureFieldNum)
	}

	var maximumTemperature: Measurement<UnitTemperature>? {
		garmin.measurement(SegmentLapMesg.maxTemperatureFieldNum)
	}

	var eventType: AGFitEnumValue? {
		garmin.enumValue(SegmentLapMesg.eventTypeFieldNum, name: AGFitGarminNames.eventType)
	}

	var totalDistance: Measurement<UnitLength>? {
		garmin.measurement(SegmentLapMesg.totalDistanceFieldNum)
	}

	var name: String? {
		garmin.string(SegmentLapMesg.nameFieldNum)
	}

	var uuid: String? {
		garmin.string(SegmentLapMesg.uuidFieldNum)
	}
}
