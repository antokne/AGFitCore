//
//  AGFitLap+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitLap {

	var timestamp: Date? {
		lap.timeStamp?.recordDate
	}

	var startTime: Date? {
		lap.startTime?.recordDate
	}

	var totalTimerTime: Measurement<UnitDuration>? {
		lap.totalTimerTime
	}

	var totalElapsedTime: Measurement<UnitDuration>? {
		lap.totalElapsedTime
	}

	var totalMovingTime: Measurement<UnitDuration>? {
		lap.totalMovingTime
	}

	var sport: AGFitEnumValue? {
		lap.sport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}

	var subSport: AGFitEnumValue? {
		lap.subSport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}

	var totalWork: Measurement<UnitEnergy>? {
		lap.totalWork
	}

	var averageSpeed: Measurement<UnitSpeed>? {
		lap.averageSpeed
	}

	var maximumSpeed: Measurement<UnitSpeed>? {
		lap.maximumSpeed
	}

	var averageCadence: Measurement<UnitCadence>? {
		lap.averageCadence
	}

	var maximumCadence: Measurement<UnitCadence>? {
		lap.maximumCadence
	}

	var averageHeartRate: Measurement<UnitCadence>? {
		lap.averageHeartRate
	}

	var maximumHeartRate: Measurement<UnitCadence>? {
		lap.maximumHeartRate
	}

	var averagePower: Measurement<UnitPower>? {
		lap.averagePower
	}

	var maximumPower: Measurement<UnitPower>? {
		lap.maximumPower
	}

	var normalizedPower: Measurement<UnitPower>? {
		lap.normalizedPower
	}

	var leftRightBalancePercent: UInt16? {
		lap.leftRightBalance?.percentContribution
	}

	var totalAscent: Measurement<UnitLength>? {
		lap.totalAscent
	}

	var totalDescent: Measurement<UnitLength>? {
		lap.totalDescent
	}

	var minimumAltitude: Measurement<UnitLength>? {
		lap.minimumAltitude
	}

	var maximumAltitude: Measurement<UnitLength>? {
		lap.maximumAltitude
	}

	var maximumPositiveGrade: Measurement<UnitPercent>? {
		lap.maximumPositiveGrade
	}

	var maximumNegitiveGrade: Measurement<UnitPercent>? {
		lap.maximumNegitiveGrade
	}

	var averageTemperature: Measurement<UnitTemperature>? {
		lap.averageTemperature
	}

	var maximumTemperature: Measurement<UnitTemperature>? {
		lap.maximumTemperature
	}

	var eventType: AGFitEnumValue? {
		lap.eventType.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.name) }
	}

	var timeInPowerZone: [Measurement<UnitDuration>] {
		lap.timeInPowerZone
	}

	var timeInHrZone: [Measurement<UnitDuration>] {
		lap.timeInHrZone
	}
}
