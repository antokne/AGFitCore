//
//  AGFitSession.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Session message (18).
public struct AGFitSession: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not a Session message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .session else { return nil }
		self.message = message
	}

	/// Makes a new Session message.
	///
	/// - Parameters:
	///   - averagePower: The power values are in watts.
	public init(
		startTime: Date? = nil,
		sport: AGFitSport? = nil,
		totalTimerTime: TimeInterval? = nil,
		totalDistance: Measurement<UnitLength>? = nil,
		totalCalories: Measurement<UnitEnergy>? = nil,
		averageSpeed: Measurement<UnitSpeed>? = nil,
		maximumSpeed: Measurement<UnitSpeed>? = nil,
		averageHeartRate: UInt8? = nil,
		maximumHeartRate: UInt8? = nil,
		averageCadence: UInt8? = nil,
		maximumCadence: UInt8? = nil,
		averagePower: Double? = nil,
		maximumPower: Double? = nil,
		totalAscent: Measurement<UnitLength>? = nil,
		totalDescent: Measurement<UnitLength>? = nil,
		normalizedPower: Double? = nil,
		thresholdPower: Double? = nil,
		totalWork: Measurement<UnitEnergy>? = nil,
		trainingStressScore: Double? = nil,
		intensityFactor: Double? = nil
	) {
		let session = AGFitGarminMessage.new(.session)
		session.setDate(SessionMesg.startTimeFieldNum, startTime)
		session.setValue(SessionMesg.sportFieldNum, sport?.rawValue)
		session.setValue(SessionMesg.totalTimerTimeFieldNum, totalTimerTime)
		session.setValue(SessionMesg.totalDistanceFieldNum, totalDistance?.converted(to: .meters).value)
		session.setValue(SessionMesg.totalCaloriesFieldNum, totalCalories?.converted(to: .kilocalories).value)
		// The speed is in the standard and the enhanced fields, as in the rebuilt summaries.
		let averageSpeed = averageSpeed?.converted(to: .metersPerSecond).value
		let maximumSpeed = maximumSpeed?.converted(to: .metersPerSecond).value
		session.setValue(SessionMesg.avgSpeedFieldNum, averageSpeed)
		session.setValue(SessionMesg.enhancedAvgSpeedFieldNum, averageSpeed)
		session.setValue(SessionMesg.maxSpeedFieldNum, maximumSpeed)
		session.setValue(SessionMesg.enhancedMaxSpeedFieldNum, maximumSpeed)
		session.setValue(SessionMesg.avgHeartRateFieldNum, averageHeartRate)
		session.setValue(SessionMesg.maxHeartRateFieldNum, maximumHeartRate)
		session.setValue(SessionMesg.avgCadenceFieldNum, averageCadence)
		session.setValue(SessionMesg.maxCadenceFieldNum, maximumCadence)
		session.setValue(SessionMesg.avgPowerFieldNum, averagePower)
		session.setValue(SessionMesg.maxPowerFieldNum, maximumPower)
		session.setValue(SessionMesg.totalAscentFieldNum, totalAscent?.converted(to: .meters).value)
		session.setValue(SessionMesg.totalDescentFieldNum, totalDescent?.converted(to: .meters).value)
		session.setValue(SessionMesg.normalizedPowerFieldNum, normalizedPower)
		session.setValue(SessionMesg.thresholdPowerFieldNum, thresholdPower)
		session.setValue(SessionMesg.totalWorkFieldNum, totalWork?.converted(to: .joules).value)
		session.setValue(SessionMesg.trainingStressScoreFieldNum, trainingStressScore)
		session.setValue(SessionMesg.intensityFactorFieldNum, intensityFactor)
		self.message = AGFitMessage(session)
	}

}

// MARK: - Rebuild

extension AGFitSession {

	/// The sport, or nil when the message has no sport.
	var sportType: AGFitSport? {
		garmin.integer(SessionMesg.sportFieldNum, as: UInt8.self).map(AGFitSport.init(rawValue:))
	}

	/// The sub sport, or nil when the message has no sub sport.
	var subSportType: AGFitSubSport? {
		garmin.integer(SessionMesg.subSportFieldNum, as: UInt8.self).map(AGFitSubSport.init(rawValue:))
	}

	/// Moves the speed values from the enhanced fields (124, 125) to the standard fields (14, 15).
	func moveSpeedToStandardFields() {
		for (enhanced, standard) in [(SessionMesg.enhancedAvgSpeedFieldNum, SessionMesg.avgSpeedFieldNum), (SessionMesg.enhancedMaxSpeedFieldNum, SessionMesg.maxSpeedFieldNum)] {
			garmin.moveValue(from: enhanced, to: standard)
		}
	}

}

extension AGFitSession {
	/// The typed message of a new Garmin message.
	init(newMessage message: AGFitMessage) {
		self.message = message
	}

}
