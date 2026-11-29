//
//  AGFitLap.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

/// A typed view of a Lap message (19).
public struct AGFitLap {
	public let message: AGFitMessage
	let lap: LapMessage

	/// The typed view of `message`, or nil when it is not a Lap message.
	public init?(_ message: AGFitMessage) {
		guard let lap = message.fitMessage as? LapMessage else { return nil }
		self.message = message
		self.lap = lap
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
		lap.totalDistance
	}
}
