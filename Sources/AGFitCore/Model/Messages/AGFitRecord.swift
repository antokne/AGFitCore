//
//  AGFitRecord.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

/// The typed message for a Record or Paused Record message (20 or 65280).
public struct AGFitRecord {
	public let message: AGFitMessage
	let record: RecordMessage

	/// The typed message for `message`, or nil when it is not a Record or Paused Record message.
	public init?(_ message: AGFitMessage) {
		guard let record = message.fitMessage as? RecordMessage else { return nil }
		self.message = message
		self.record = record
	}
}

// MARK: - Fields for the message text

extension AGFitRecord {

	var isPaused: Bool {
		record is PausedMessage
	}

	var timestamp: Date? {
		record.timeStamp?.recordDate
	}

	var latitude: Measurement<UnitAngle>? {
		record.position?.latitude
	}

	var longitude: Measurement<UnitAngle>? {
		record.position?.longitude
	}

	var distance: Measurement<UnitLength>? {
		record.distance
	}

	var altitude: Measurement<UnitLength>? {
		record.altitude
	}

	var speed: Measurement<UnitSpeed>? {
		record.speed
	}

	var power: Measurement<UnitPower>? {
		record.power
	}

	var grade: Measurement<UnitPercent>? {
		record.grade
	}

	var gpsAccuracy: Measurement<UnitLength>? {
		record.gpsAccuracy
	}

	var verticalSpeed: Measurement<UnitSpeed>? {
		record.verticalSpeed
	}

	var heartRate: Measurement<UnitCadence>? {
		record.heartRate
	}

	var cadence: Measurement<UnitCadence>? {
		record.cadence
	}

	var temperature: Measurement<UnitTemperature>? {
		record.temperature
	}

	var leftRightBalancePercent: UInt8? {
		record.leftRightBalance?.percentContribution
	}

	var activity: AGFitEnumValue? {
		record.activity.map { AGFitEnumValue(rawValue: Int($0.rawValue)) }
	}

	var torqueEffectivenessLeft: Measurement<UnitPercent>? {
		record.torqueEffectiveness?.left
	}

	var torqueEffectivenessRight: Measurement<UnitPercent>? {
		record.torqueEffectiveness?.right
	}

	var pedalSmoothnessCombined: Measurement<UnitPercent>? {
		record.pedalSmoothness?.combined
	}

	var zone: UInt8? {
		record.zone
	}
}

// MARK: - Changes

extension AGFitRecord {

	init(_ record: RecordMessage) {
		self.message = AGFitMessage(record)
		self.record = record
	}

	/// A new Record (20) with the fields of this Paused Record.
	func convertedToRecord() -> AGFitRecord {
		AGFitRecord(RecordMessage(converting: record))
	}

	/// Sets the distance. The change is in the message that `message` holds.
	func setDistance(_ distance: Measurement<UnitLength>?) {
		record.setDistance(distance)
	}
}

// MARK: - New recordings

extension AGFitRecord {

	/// Makes a Record message. All values are in SI units.
	///
	/// - Parameters:
	///   - latitude: In degrees. The record has a position only when it has a latitude and a longitude.
	///   - longitude: In degrees.
	///   - distance: In meters.
	///   - altitude: In meters.
	///   - speed: In meters per second.
	///   - gpsAccuracy: In meters.
	init(timestamp: Date,
		 latitude: Double? = nil,
		 longitude: Double? = nil,
		 distance: Double? = nil,
		 altitude: Double? = nil,
		 speed: Double? = nil,
		 gpsAccuracy: Double? = nil) {
		var position: Position?
		if let latitude, let longitude {
			position = Position(latitude: Measurement(value: latitude, unit: UnitAngle.degrees),
								longitude: Measurement(value: longitude, unit: UnitAngle.degrees))
		}
		self.init(RecordMessage(timeStamp: FitTime(date: timestamp),
								position: position,
								distance: distance.map { Measurement(value: $0, unit: UnitLength.meters) },
								altitude: altitude.map { Measurement(value: $0, unit: UnitLength.meters) },
								speed: speed.map { Measurement(value: $0, unit: UnitSpeed.metersPerSecond) },
								gpsAccuracy: gpsAccuracy.map { Measurement(value: $0, unit: UnitLength.meters) }))
	}
}
