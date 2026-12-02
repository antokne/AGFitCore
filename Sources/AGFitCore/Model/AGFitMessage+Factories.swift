//
//  AGFitMessage+Factories.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

/// Makes new messages, for example for previews and tests.
extension AGFitMessage {

	/// A Record, or a Paused Record (65280) when `paused` is true.
	///
	/// - Parameters:
	///   - latitude: In degrees. The record has a position only when it has a latitude and a longitude.
	///   - longitude: In degrees.
	///   - power: The power in watts.
	///   - heartRate: The heart rate in beats per minute.
	///   - cadence: The cadence in revolutions per minute.
	public static func record(
		timestamp: Date,
		latitude: Double? = nil,
		longitude: Double? = nil,
		distance: Measurement<UnitLength>? = nil,
		altitude: Measurement<UnitLength>? = nil,
		speed: Measurement<UnitSpeed>? = nil,
		power: Double? = nil,
		heartRate: UInt8? = nil,
		cadence: UInt8? = nil,
		paused: Bool = false
	) -> AGFitMessage {
		let record = AGFitGarminMessage.new(.record)
		record.setDate(RecordMesg.timestampFieldNum, timestamp)
		if let latitude, let longitude {
			record.setValue(RecordMesg.positionLatFieldNum, (latitude / AGFitGarminUnits.degreesPerSemicircle).rounded())
			record.setValue(RecordMesg.positionLongFieldNum, (longitude / AGFitGarminUnits.degreesPerSemicircle).rounded())
		}
		record.setValue(RecordMesg.distanceFieldNum, distance?.converted(to: .meters).value)
		record.setValue(RecordMesg.altitudeFieldNum, altitude?.converted(to: .meters).value)
		record.setValue(RecordMesg.speedFieldNum, speed?.converted(to: .metersPerSecond).value)
		record.setValue(RecordMesg.powerFieldNum, power)
		record.setValue(RecordMesg.heartRateFieldNum, heartRate)
		record.setValue(RecordMesg.cadenceFieldNum, cadence)
		guard paused else {
			return AGFitMessage(record)
		}
		return AGFitMessage(record.copy(messageNumber: AGFitGarminMessage.pausedRecordNumber))
	}

	/// A File ID message for an activity file.
	public static func fileId(timeCreated: Date) -> AGFitMessage {
		let fileId = AGFitGarminMessage.new(.fileId)
		fileId.setValue(FileIdMesg.typeFieldNum, File.activity.rawValue)
		fileId.setDate(FileIdMesg.timeCreatedFieldNum, timeCreated)
		return AGFitMessage(fileId)
	}

	/// A timer event.
	public static func timerEvent(timestamp: Date, type: AGFitTimerEventType) -> AGFitMessage {
		AGFitEvent.timer(type: type, date: timestamp, template: nil).message
	}

	/// A Device Info message with only a timestamp.
	public static func deviceInfo(timestamp: Date) -> AGFitMessage {
		AGFitDeviceInfo(timestamp: timestamp).message
	}

	/// A Lap message with its times.
	public static func lap(
		timestamp: Date,
		startTime: Date,
		totalElapsedTime: TimeInterval,
		totalTimerTime: TimeInterval
	) -> AGFitMessage {
		let lap = AGFitGarminMessage.new(.lap)
		lap.setDate(LapMesg.timestampFieldNum, timestamp)
		lap.setDate(LapMesg.startTimeFieldNum, startTime)
		lap.setValue(LapMesg.totalElapsedTimeFieldNum, totalElapsedTime)
		lap.setValue(LapMesg.totalTimerTimeFieldNum, totalTimerTime)
		return AGFitMessage(lap)
	}

	/// A Session message with its times.
	public static func session(
		timestamp: Date,
		startTime: Date,
		totalElapsedTime: TimeInterval,
		totalTimerTime: TimeInterval
	) -> AGFitMessage {
		let session = AGFitGarminMessage.new(.session)
		session.setDate(SessionMesg.timestampFieldNum, timestamp)
		session.setDate(SessionMesg.startTimeFieldNum, startTime)
		session.setValue(SessionMesg.totalElapsedTimeFieldNum, totalElapsedTime)
		session.setValue(SessionMesg.totalTimerTimeFieldNum, totalTimerTime)
		return AGFitMessage(session)
	}
}
