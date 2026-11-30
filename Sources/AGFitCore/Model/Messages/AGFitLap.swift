//
//  AGFitLap.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Lap message (19).
public struct AGFitLap: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let lap: LapMessage?

	/// The typed message for `message`, or nil when it is not a Lap message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .lap else { return nil }
		self.message = message
		self.lap = message.fitMessage as? LapMessage
	}

	/// Makes a new Lap message.
	///
	/// - Parameters:
	///   - averagePower: The average power in watts.
	public init(
		startTime: Date? = nil,
		totalElapsedTime: TimeInterval? = nil,
		totalTimerTime: TimeInterval? = nil,
		totalDistance: Measurement<UnitLength>? = nil,
		averageSpeed: Measurement<UnitSpeed>? = nil,
		averageHeartRate: UInt8? = nil,
		averagePower: Double? = nil,
		totalAscent: Measurement<UnitLength>? = nil
	) {
		let lap = LapMessage(startTime: startTime.map { FitTime(date: $0) },
							 totalElapsedTime: totalElapsedTime.map { Measurement(value: $0, unit: UnitDuration.seconds) },
							 totalTimerTime: totalTimerTime.map { Measurement(value: $0, unit: UnitDuration.seconds) },
							 totalDistance: totalDistance,
							 averageSpeed: averageSpeed,
							 averageHeartRate: averageHeartRate,
							 averagePower: averagePower.map { Measurement(value: $0, unit: UnitPower.watts) },
							 totalAscent: totalAscent)
		self.message = AGFitMessage(lap)
		self.lap = lap
	}

	init(_ lap: LapMessage) {
		self.message = AGFitMessage(lap)
		self.lap = lap
	}

	/// The total distance of the lap.
	public var totalDistance: Measurement<UnitLength>? {
		lap?.totalDistance ?? garmin?.measurement(LapMesg.totalDistanceFieldNum)
	}
}

// MARK: - Rebuild

extension AGFitLap {

	/// The sport, or nil when the message has no sport.
	var sportType: AGFitSport? {
		lap?.sport.map { AGFitSport(rawValue: $0.rawValue) } ?? garmin?.integer(LapMesg.sportFieldNum, as: UInt8.self).map(AGFitSport.init(rawValue:))
	}

	/// The sub sport, or nil when the message has no sub sport.
	var subSportType: AGFitSubSport? {
		lap?.subSport.map { AGFitSubSport(rawValue: $0.rawValue) } ?? garmin?.integer(LapMesg.subSportFieldNum, as: UInt8.self).map(AGFitSubSport.init(rawValue:))
	}

	/// Moves the speed values from the enhanced fields (110, 111) to the standard fields (13, 14).
	func moveSpeedToStandardFields() {
		lap?.moveSpeedToStandardFields()
		for (enhanced, standard) in [(LapMesg.enhancedAvgSpeedFieldNum, LapMesg.avgSpeedFieldNum), (LapMesg.enhancedMaxSpeedFieldNum, LapMesg.maxSpeedFieldNum)] {
			garmin?.moveValue(from: enhanced, to: standard)
		}
	}
}

extension AGFitLap {
	/// The typed message of a new Garmin message.
	init(newMessage message: AGFitMessage) {
		self.message = message
		self.lap = nil
	}
}
