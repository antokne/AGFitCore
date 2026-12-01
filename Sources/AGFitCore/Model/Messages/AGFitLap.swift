//
//  AGFitLap.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Lap message (19).
public struct AGFitLap: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not a Lap message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .lap else { return nil }
		self.message = message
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
		let lap = AGFitGarminMessage.new(.lap)
		lap.setDate(LapMesg.startTimeFieldNum, startTime)
		lap.setValue(LapMesg.totalElapsedTimeFieldNum, totalElapsedTime)
		lap.setValue(LapMesg.totalTimerTimeFieldNum, totalTimerTime)
		lap.setValue(LapMesg.totalDistanceFieldNum, totalDistance?.converted(to: .meters).value)
		// The speed is in the standard and the enhanced fields, as in the rebuilt summaries.
		let averageSpeed = averageSpeed?.converted(to: .metersPerSecond).value
		lap.setValue(LapMesg.avgSpeedFieldNum, averageSpeed)
		lap.setValue(LapMesg.enhancedAvgSpeedFieldNum, averageSpeed)
		lap.setValue(LapMesg.avgHeartRateFieldNum, averageHeartRate)
		lap.setValue(LapMesg.avgPowerFieldNum, averagePower)
		lap.setValue(LapMesg.totalAscentFieldNum, totalAscent?.converted(to: .meters).value)
		self.message = AGFitMessage(lap)
	}


	/// The total distance of the lap.
	public var totalDistance: Measurement<UnitLength>? {
		garmin.measurement(LapMesg.totalDistanceFieldNum)
	}
}

// MARK: - Rebuild

extension AGFitLap {

	/// The sport, or nil when the message has no sport.
	var sportType: AGFitSport? {
		garmin.integer(LapMesg.sportFieldNum, as: UInt8.self).map(AGFitSport.init(rawValue:))
	}

	/// The sub sport, or nil when the message has no sub sport.
	var subSportType: AGFitSubSport? {
		garmin.integer(LapMesg.subSportFieldNum, as: UInt8.self).map(AGFitSubSport.init(rawValue:))
	}

	/// Moves the speed values from the enhanced fields (110, 111) to the standard fields (13, 14).
	func moveSpeedToStandardFields() {
		for (enhanced, standard) in [(LapMesg.enhancedAvgSpeedFieldNum, LapMesg.avgSpeedFieldNum), (LapMesg.enhancedMaxSpeedFieldNum, LapMesg.maxSpeedFieldNum)] {
			garmin.moveValue(from: enhanced, to: standard)
		}
	}

}

extension AGFitLap {
	/// The typed message of a new Garmin message.
	init(newMessage message: AGFitMessage) {
		self.message = message
	}

}
