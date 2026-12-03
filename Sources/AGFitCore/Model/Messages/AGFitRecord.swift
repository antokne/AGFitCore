//
//  AGFitRecord.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Record or Paused Record message (20 or 65280).
public struct AGFitRecord: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not a Record or Paused Record message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .record || message.kind == .pausedRecord else { return nil }
		self.message = message
	}
}

// MARK: - Fields for the message text

extension AGFitRecord {

	var isPaused: Bool {
		garmin.globalNumber == AGFitGarminMessage.pausedRecordNumber
	}


	var timestamp: Date? {
		garmin.date(RecordMesg.timestampFieldNum)
	}

	var latitude: Measurement<UnitAngle>? {
		garmin.measurement(RecordMesg.positionLatFieldNum)
	}

	var longitude: Measurement<UnitAngle>? {
		garmin.measurement(RecordMesg.positionLongFieldNum)
	}

	var distance: Measurement<UnitLength>? {
		garmin.measurement(RecordMesg.distanceFieldNum)
	}

	var altitude: Measurement<UnitLength>? {
		garmin.measurement(first: [RecordMesg.enhancedAltitudeFieldNum, RecordMesg.altitudeFieldNum])
	}

	var speed: Measurement<UnitSpeed>? {
		garmin.measurement(first: [RecordMesg.enhancedSpeedFieldNum, RecordMesg.speedFieldNum])
	}

	var power: Measurement<UnitPower>? {
		garmin.measurement(RecordMesg.powerFieldNum)
	}

	var grade: Measurement<UnitPercent>? {
		garmin.measurement(RecordMesg.gradeFieldNum)
	}

	var gpsAccuracy: Measurement<UnitLength>? {
		garmin.measurement(RecordMesg.gpsAccuracyFieldNum)
	}

	var verticalSpeed: Measurement<UnitSpeed>? {
		garmin.measurement(RecordMesg.verticalSpeedFieldNum)
	}

	var heartRate: Measurement<UnitCadence>? {
		garmin.measurement(RecordMesg.heartRateFieldNum)
	}

	var cadence: Measurement<UnitCadence>? {
		garmin.measurement(RecordMesg.cadenceFieldNum)
	}

	var temperature: Measurement<UnitTemperature>? {
		garmin.measurement(RecordMesg.temperatureFieldNum)
	}

	var leftRightBalancePercent: UInt8? {
		garmin.integer(RecordMesg.leftRightBalanceFieldNum, as: UInt8.self).map { $0 & 0x7F }
	}

	var activity: AGFitEnumValue? {
		garmin.enumValue(RecordMesg.activityTypeFieldNum)
	}

	var torqueEffectivenessLeft: Measurement<UnitPercent>? {
		garmin.measurement(RecordMesg.leftTorqueEffectivenessFieldNum)
	}

	var torqueEffectivenessRight: Measurement<UnitPercent>? {
		garmin.measurement(RecordMesg.rightTorqueEffectivenessFieldNum)
	}

	var pedalSmoothnessCombined: Measurement<UnitPercent>? {
		garmin.measurement(RecordMesg.combinedPedalSmoothnessFieldNum)
	}

	var zone: UInt8? {
		garmin.integer(RecordMesg.zoneFieldNum, as: UInt8.self)
	}

	/// The calories from the start of the activity (field 33), in kcal.
	var accumulatedCalories: Double? {
		garmin.double(RecordMesg.caloriesFieldNum)
	}

	/// The numeric value of the developer field with this name, for example "ascent".
	///
	/// Nil when the Record has no developer field with this name, or the value is not a number.
	func developerNumber(named name: String) -> Double? {
		message.developerValues.lazy
			.filter { $0.fieldName == name }
			.compactMap { $0.value.flatMap(AGFitGarminValue.double) }
			.first
	}
}

// MARK: - Changes

extension AGFitRecord {

	/// A new Record (20) with the fields of this Paused Record.
	func convertedToRecord() -> AGFitRecord? {
		AGFitRecord(AGFitMessage(garmin.copy(messageNumber: MesgNum.record.rawValue)))
	}


	/// Sets the distance. The change is in the message that `message` holds.
	func setDistance(_ distance: Measurement<UnitLength>?) {
		garmin.setValue(RecordMesg.distanceFieldNum, distance?.converted(to: .meters).value)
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
		let record = AGFitGarminMessage.new(.record)
		record.setDate(RecordMesg.timestampFieldNum, timestamp)
		if let latitude, let longitude {
			record.setValue(RecordMesg.positionLatFieldNum, (latitude / AGFitGarminUnits.degreesPerSemicircle).rounded())
			record.setValue(RecordMesg.positionLongFieldNum, (longitude / AGFitGarminUnits.degreesPerSemicircle).rounded())
		}
		record.setValue(RecordMesg.distanceFieldNum, distance)
		record.setValue(RecordMesg.altitudeFieldNum, altitude)
		record.setValue(RecordMesg.speedFieldNum, speed)
		record.setValue(RecordMesg.gpsAccuracyFieldNum, gpsAccuracy)
		self.message = AGFitMessage(record)
	}

}
