//
//  AGFitSegmentLap+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitSegmentLap {

	var timestamp: Date? {
		segmentLap.timeStamp?.recordDate
	}

	var startTime: Date? {
		segmentLap.startTime?.recordDate
	}

	var totalTimerTime: Measurement<UnitDuration>? {
		segmentLap.totalTimerTime
	}

	var totalElapsedTime: Measurement<UnitDuration>? {
		segmentLap.totalElapsedTime
	}

	var totalMovingTime: Measurement<UnitDuration>? {
		segmentLap.totalMovingTime
	}

	var sport: AGFitEnumValue? {
		segmentLap.sport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}

	var subSport: AGFitEnumValue? {
		segmentLap.subSport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}

	var totalWork: Measurement<UnitEnergy>? {
		segmentLap.totalWork
	}

	var averageSpeed: Measurement<UnitSpeed>? {
		segmentLap.averageSpeed
	}

	var maximumSpeed: Measurement<UnitSpeed>? {
		segmentLap.maximumSpeed
	}

	var averageCadence: Measurement<UnitCadence>? {
		segmentLap.averageCadence
	}

	var maximumCadence: Measurement<UnitCadence>? {
		segmentLap.maximumCadence
	}

	var averageHeartRate: Measurement<UnitCadence>? {
		segmentLap.averageHeartRate
	}

	var maximumHeartRate: Measurement<UnitCadence>? {
		segmentLap.maximumHeartRate
	}

	var averagePower: Measurement<UnitPower>? {
		segmentLap.averagePower
	}

	var maximumPower: Measurement<UnitPower>? {
		segmentLap.maximumPower
	}

	var normalizedPower: Measurement<UnitPower>? {
		segmentLap.normalizedPower
	}

	var leftRightBalancePercent: UInt16? {
		segmentLap.leftRightBalance?.percentContribution
	}

	var totalAscent: Measurement<UnitLength>? {
		segmentLap.totalAscent
	}

	var totalDescent: Measurement<UnitLength>? {
		segmentLap.totalDescent
	}

	var minimumAltitude: Measurement<UnitLength>? {
		segmentLap.minimumAltitude
	}

	var maximumAltitude: Measurement<UnitLength>? {
		segmentLap.maximumAltitude
	}

	var maximumPositiveGrade: Measurement<UnitPercent>? {
		segmentLap.maximumPositiveGrade
	}

	var maximumNegitiveGrade: Measurement<UnitPercent>? {
		segmentLap.maximumNegitiveGrade
	}

	var averageTemperature: Measurement<UnitTemperature>? {
		segmentLap.averageTemperature
	}

	var maximumTemperature: Measurement<UnitTemperature>? {
		segmentLap.maximumTemperature
	}

	var eventType: AGFitEnumValue? {
		segmentLap.eventType.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.name) }
	}

	var totalDistance: Measurement<UnitLength>? {
		segmentLap.totalDistance
	}

	var name: String? {
		segmentLap.name
	}

	var uuid: String? {
		segmentLap.uuid
	}
}
