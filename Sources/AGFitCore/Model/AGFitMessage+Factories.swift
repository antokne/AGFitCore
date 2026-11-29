//
//  AGFitMessage+Factories.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

/// Makes new messages, for example for previews and tests.
extension AGFitMessage {

	/// A Record, or a Paused Record (65280) when `paused` is true.
	///
	/// - Parameters:
	///   - power: The power in watts.
	///   - heartRate: The heart rate in beats per minute.
	///   - cadence: The cadence in revolutions per minute.
	public static func record(
		timestamp: Date,
		distance: Measurement<UnitLength>? = nil,
		altitude: Measurement<UnitLength>? = nil,
		speed: Measurement<UnitSpeed>? = nil,
		power: Double? = nil,
		heartRate: UInt8? = nil,
		cadence: UInt8? = nil,
		paused: Bool = false
	) -> AGFitMessage {
		let record = RecordMessage(timeStamp: FitTime(date: timestamp),
								   distance: distance,
								   altitude: altitude,
								   speed: speed,
								   power: power.map { Measurement(value: $0, unit: UnitPower.watts) },
								   heartRate: heartRate,
								   cadence: cadence)
		return AGFitMessage(paused ? PausedMessage(converting: record) : record)
	}

	/// A timer event.
	public static func timerEvent(timestamp: Date, type: AGFitTimerEventType) -> AGFitMessage {
		AGFitMessage(EventMessage(timeStamp: FitTime(date: timestamp), event: .timer, eventType: type.eventType))
	}

	/// A Device Info message with only a timestamp.
	public static func deviceInfo(timestamp: Date) -> AGFitMessage {
		AGFitMessage(DeviceInfoMessage(timeStamp: FitTime(date: timestamp)))
	}

	/// A Lap message with its times.
	public static func lap(
		timestamp: Date,
		startTime: Date,
		totalElapsedTime: TimeInterval,
		totalTimerTime: TimeInterval
	) -> AGFitMessage {
		AGFitMessage(LapMessage(timeStamp: FitTime(date: timestamp),
								startTime: FitTime(date: startTime),
								totalElapsedTime: Measurement(value: totalElapsedTime, unit: UnitDuration.seconds),
								totalTimerTime: Measurement(value: totalTimerTime, unit: UnitDuration.seconds)))
	}

	/// A Session message with its times.
	public static func session(
		timestamp: Date,
		startTime: Date,
		totalElapsedTime: TimeInterval,
		totalTimerTime: TimeInterval
	) -> AGFitMessage {
		AGFitMessage(SessionMessage(timeStamp: FitTime(date: timestamp),
									startTime: FitTime(date: startTime),
									totalElapsedTime: Measurement(value: totalElapsedTime, unit: UnitDuration.seconds),
									totalTimerTime: Measurement(value: totalTimerTime, unit: UnitDuration.seconds)))
	}
}
