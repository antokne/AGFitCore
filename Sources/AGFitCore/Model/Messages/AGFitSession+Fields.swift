//
//  AGFitSession+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitSession {

	var timestamp: Date? {
		session.timeStamp?.recordDate
	}

	var startTime: Date? {
		session.startTime?.recordDate
	}

	var totalTimerTime: Measurement<UnitDuration>? {
		session.totalTimerTime
	}

	var totalElapsedTime: Measurement<UnitDuration>? {
		session.totalElapsedTime
	}

	var totalMovingTime: Measurement<UnitDuration>? {
		session.totalMovingTime
	}

	var sport: AGFitEnumValue? {
		session.sport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}

	var subSport: AGFitEnumValue? {
		session.subSport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}

	var totalWork: Measurement<UnitEnergy>? {
		session.totalWork
	}

	var averageSpeed: Measurement<UnitSpeed>? {
		session.averageSpeed
	}

	var maximumSpeed: Measurement<UnitSpeed>? {
		session.maximumSpeed
	}

	var averageCadence: Measurement<UnitCadence>? {
		session.averageCadence
	}

	var maximumCadence: Measurement<UnitCadence>? {
		session.maximumCadence
	}

	var averageHeartRate: Measurement<UnitCadence>? {
		session.averageHeartRate
	}

	var maximumHeartRate: Measurement<UnitCadence>? {
		session.maximumHeartRate
	}

	var averagePower: Measurement<UnitPower>? {
		session.averagePower
	}

	var maximumPower: Measurement<UnitPower>? {
		session.maximumPower
	}

	var normalizedPower: Measurement<UnitPower>? {
		session.normalizedPower
	}

	var leftRightBalancePercent: UInt16? {
		session.leftRightBalance?.percentContribution
	}

	var totalAscent: Measurement<UnitLength>? {
		session.totalAscent
	}

	var totalDescent: Measurement<UnitLength>? {
		session.totalDescent
	}

	var minimumAltitude: Measurement<UnitLength>? {
		session.minimumAltitude
	}

	var maximumAltitude: Measurement<UnitLength>? {
		session.maximumAltitude
	}

	var maximumPositiveGrade: Measurement<UnitPercent>? {
		session.maximumPositiveGrade
	}

	var maximumNegitiveGrade: Measurement<UnitPercent>? {
		session.maximumNegitiveGrade
	}

	var averageTemperature: Measurement<UnitTemperature>? {
		session.averageTemperature
	}

	var maximumTemperature: Measurement<UnitTemperature>? {
		session.maximumTemperature
	}

	var eventType: AGFitEnumValue? {
		session.eventType.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.name) }
	}

	var timeInPowerZone: [Measurement<UnitDuration>] {
		session.timeInPowerZone
	}

	var timeInHrZone: [Measurement<UnitDuration>] {
		session.timeInHrZone
	}

	var trainingStressScore: Measurement<UnitCount>? {
		session.trainingStressScore
	}

	var intensityFactor: Measurement<UnitCount>? {
		session.intensityFactor
	}

	var thresholdPower: Measurement<UnitPower>? {
		session.thresholdPower
	}
}

extension AGFitSession {

	var totalCalories: Measurement<UnitEnergy>? {
		session.totalCalories
	}

	var totalDistance: Measurement<UnitLength>? {
		session.totalDistance
	}
}
