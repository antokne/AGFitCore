//
//  AGFitRecord.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Record or Paused Record message (20 or 65280).
public struct AGFitRecord: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let record: RecordMessage?

	/// The typed message for `message`, or nil when it is not a Record or Paused Record message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .record || message.kind == .pausedRecord else { return nil }
		self.message = message
		self.record = message.fitMessage as? RecordMessage
	}
}

// MARK: - Fields for the message text

extension AGFitRecord {

	var isPaused: Bool {
		if let record {
			return record is PausedMessage
		}
		return garmin?.globalNumber == AGFitGarminMessage.pausedRecordNumber
	}

	var timestamp: Date? {
		record?.timeStamp?.recordDate ?? garmin?.date(RecordMesg.timestampFieldNum)
	}

	var latitude: Measurement<UnitAngle>? {
		record?.position?.latitude ?? garmin?.measurement(RecordMesg.positionLatFieldNum)
	}

	var longitude: Measurement<UnitAngle>? {
		record?.position?.longitude ?? garmin?.measurement(RecordMesg.positionLongFieldNum)
	}

	var distance: Measurement<UnitLength>? {
		record?.distance ?? garmin?.measurement(RecordMesg.distanceFieldNum)
	}

	var altitude: Measurement<UnitLength>? {
		record?.altitude ?? garmin?.measurement(first: [RecordMesg.enhancedAltitudeFieldNum, RecordMesg.altitudeFieldNum])
	}

	var speed: Measurement<UnitSpeed>? {
		record?.speed ?? garmin?.measurement(first: [RecordMesg.enhancedSpeedFieldNum, RecordMesg.speedFieldNum])
	}

	var power: Measurement<UnitPower>? {
		record?.power ?? garmin?.measurement(RecordMesg.powerFieldNum)
	}

	var grade: Measurement<UnitPercent>? {
		record?.grade ?? garmin?.measurement(RecordMesg.gradeFieldNum)
	}

	var gpsAccuracy: Measurement<UnitLength>? {
		record?.gpsAccuracy ?? garmin?.measurement(RecordMesg.gpsAccuracyFieldNum)
	}

	var verticalSpeed: Measurement<UnitSpeed>? {
		record?.verticalSpeed ?? garmin?.measurement(RecordMesg.verticalSpeedFieldNum)
	}

	var heartRate: Measurement<UnitCadence>? {
		record?.heartRate ?? garmin?.measurement(RecordMesg.heartRateFieldNum)
	}

	var cadence: Measurement<UnitCadence>? {
		record?.cadence ?? garmin?.measurement(RecordMesg.cadenceFieldNum)
	}

	var temperature: Measurement<UnitTemperature>? {
		record?.temperature ?? garmin?.measurement(RecordMesg.temperatureFieldNum)
	}

	var leftRightBalancePercent: UInt8? {
		record?.leftRightBalance?.percentContribution ?? garmin?.integer(RecordMesg.leftRightBalanceFieldNum, as: UInt8.self).map { $0 & 0x7F }
	}

	var activity: AGFitEnumValue? {
		record?.activity.map { AGFitEnumValue(rawValue: Int($0.rawValue)) } ?? garmin?.enumValue(RecordMesg.activityTypeFieldNum)
	}

	var torqueEffectivenessLeft: Measurement<UnitPercent>? {
		record?.torqueEffectiveness?.left ?? garmin?.measurement(RecordMesg.leftTorqueEffectivenessFieldNum)
	}

	var torqueEffectivenessRight: Measurement<UnitPercent>? {
		record?.torqueEffectiveness?.right ?? garmin?.measurement(RecordMesg.rightTorqueEffectivenessFieldNum)
	}

	var pedalSmoothnessCombined: Measurement<UnitPercent>? {
		record?.pedalSmoothness?.combined ?? garmin?.measurement(RecordMesg.combinedPedalSmoothnessFieldNum)
	}

	var zone: UInt8? {
		record?.zone ?? garmin?.integer(RecordMesg.zoneFieldNum, as: UInt8.self)
	}
}

// MARK: - Changes

extension AGFitRecord {

	init(_ record: RecordMessage) {
		self.message = AGFitMessage(record)
		self.record = record
	}

	/// A new Record (20) with the fields of this Paused Record.
	func convertedToRecord() -> AGFitRecord? {
		if let garmin {
			return AGFitRecord(AGFitMessage(garmin.copy(messageNumber: MesgNum.record.rawValue)))
		}
		return record.map { AGFitRecord(RecordMessage(converting: $0)) }
	}

	/// Sets the distance. The change is in the message that `message` holds.
	func setDistance(_ distance: Measurement<UnitLength>?) {
		record?.setDistance(distance)
		garmin?.setValue(RecordMesg.distanceFieldNum, distance?.converted(to: .meters).value)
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
