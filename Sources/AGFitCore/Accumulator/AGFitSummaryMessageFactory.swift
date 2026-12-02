//
//  AGFitSummaryMessageFactory.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 28/11/26.
//

import Foundation
import AGCore

/// Values that replace the values the factory calculates from accumulator data.
///
/// The accumulator does not calculate these values exactly, or cannot calculate them at all.
/// A nil value means "use the accumulator value", or "leave the field out" when the accumulator has no value.
public struct AGFitSummaryValues {
	public var totalElapsedTime: TimeInterval?
	public var totalTimerTime: TimeInterval?
	public var totalDistance: Double?
	public var averageSpeed: Double?
	/// The average cadence in rpm, without zero cadence. The factory truncates it to a whole number.
	public var averageCadence: Double?
	public var normalizedPower: Double?
	public var totalWork: Double?
	public var totalCalories: Double?
	public var totalAscent: Double?
	public var totalDescent: Double?
	public var trainingStressScore: Double?
	public var intensityFactor: Double?
	public var thresholdPower: Double?

	public init(totalElapsedTime: TimeInterval? = nil,
				totalTimerTime: TimeInterval? = nil,
				totalDistance: Double? = nil,
				averageSpeed: Double? = nil,
				averageCadence: Double? = nil,
				normalizedPower: Double? = nil,
				totalWork: Double? = nil,
				totalCalories: Double? = nil,
				totalAscent: Double? = nil,
				totalDescent: Double? = nil,
				trainingStressScore: Double? = nil,
				intensityFactor: Double? = nil,
				thresholdPower: Double? = nil) {
		self.totalElapsedTime = totalElapsedTime
		self.totalTimerTime = totalTimerTime
		self.totalDistance = totalDistance
		self.averageSpeed = averageSpeed
		self.averageCadence = averageCadence
		self.normalizedPower = normalizedPower
		self.totalWork = totalWork
		self.totalCalories = totalCalories
		self.totalAscent = totalAscent
		self.totalDescent = totalDescent
		self.trainingStressScore = trainingStressScore
		self.intensityFactor = intensityFactor
		self.thresholdPower = thresholdPower
	}
}

/// Makes Lap, Session and Activity messages from accumulator data.
///
/// `AGFitAccumulatorConverter` (new recordings) and `AGFitSummaryRebuilder` (changed files) both use this factory,
/// so both write the same summary fields.
///
/// The factory is the part of the summary code that makes Garmin messages. The other summary code uses only the model types.
public struct AGFitSummaryMessageFactory {

	public var sport: AGFitSport
	public var subSport: AGFitSubSport

	/// Developer field descriptions. The factory adds the radar count developer fields when a description exists.
	public var fieldDescriptions: [AGFitFieldDescription]

	public init(sport: AGFitSport, subSport: AGFitSubSport, fieldDescriptions: [AGFitFieldDescription] = []) {
		self.sport = sport
		self.subSport = subSport
		self.fieldDescriptions = fieldDescriptions
	}

	// MARK: - Lap

	/// Makes a Lap message.
	/// - Parameters:
	///   - date: The lap end time (the message timestamp).
	///   - lapData: The accumulator data of the lap.
	///   - values: Values that replace the accumulator values.
	/// - Returns: The Lap message.
	public func lap(date: Date, lapData: AGAccumulatorData, values: AGFitSummaryValues = AGFitSummaryValues()) -> AGFitLap {
		let lap = garminLap(date: date, data: lapData, totals: Totals(data: lapData, values: values))
		addRadarCount(to: lap.message, data: lapData, messageNumber: AGFitMessageNumber.lap,
					  fieldNumber: AGFitDeveloperData.RadarCountLapFieldId)
		return lap
	}

	// MARK: - Session

	/// Makes a Session message.
	/// - Parameters:
	///   - date: The session end time (the message timestamp).
	///   - sessionData: The accumulator data of the session.
	///   - numberOfLaps: The number of laps in the session.
	///   - values: Values that replace the accumulator values.
	/// - Returns: The Session message.
	public func session(date: Date,
						sessionData: AGAccumulatorData,
						numberOfLaps: UInt16 = 1,
						values: AGFitSummaryValues = AGFitSummaryValues()) -> AGFitSession {
		let session = garminSession(date: date, data: sessionData, numberOfLaps: numberOfLaps,
									totals: Totals(data: sessionData, values: values), values: values)
		addRadarCount(to: session.message, data: sessionData, messageNumber: AGFitMessageNumber.session,
					  fieldNumber: AGFitDeveloperData.RadarCountSessionFieldId)
		return session
	}

	// MARK: - Activity

	/// Makes an Activity message.
	/// - Parameters:
	///   - date: The activity end time (the message timestamp).
	///   - totalTimerTime: The timer time of all sessions.
	///   - numberOfSessions: The number of sessions.
	///   - localTimeOffset: local_timestamp − timestamp, in seconds. Nil uses the time zone of this computer.
	/// - Returns: The Activity message.
	public func activity(
		date: Date,
		totalTimerTime: TimeInterval,
		numberOfSessions: UInt16 = 1,
		localTimeOffset: TimeInterval? = nil
	) -> AGFitActivity {
		let startDateLocal = localTimeOffset.map { date.addingTimeInterval($0) }
			?? Calendar.gmt.dateBySettingTimeFrom(timeZone: TimeZone.current, of: date) ?? date
		return garminActivity(date: date, localDate: startDateLocal, totalTimerTime: totalTimerTime, numberOfSessions: numberOfSessions)
	}

	/// Adds the radar count developer field (the last radar target count of `data`), when `fieldDescriptions` describes it.
	private func addRadarCount(to message: AGFitMessage, data: AGAccumulatorData, messageNumber: UInt16, fieldNumber: UInt8) {
		guard let field = fieldDescriptions.fields(for: messageNumber).first(where: { $0.definitionNumber == fieldNumber }),
			  let count = data.value(for: .radarTargetTotalCount, avgType: .last) else {
			return
		}
		message.addDeveloperData(UInt16(count), field: field)
	}

	// MARK: - Helpers

	/// The first latitude and longitude of the data, in degrees.
	static func startCoordinate(data: AGAccumulatorData) -> (latitude: Double, longitude: Double)? {
		guard let lat = data.value(for: .latitude, avgType: .first),
			  let lng = data.value(for: .longitude, avgType: .first) else {
			return nil
		}
		return (lat, lng)
	}

	/// The summary values of a lap or a session, as FIT measurements.
	struct Totals {
		let elapsedTime: Measurement<UnitDuration>
		let timerTime: Measurement<UnitDuration>
		let distance: Measurement<UnitLength>?
		let averageSpeed: Measurement<UnitSpeed>?
		let maximumSpeed: Measurement<UnitSpeed>?
		let averageHeartRate: UInt8?
		let maximumHeartRate: UInt8?
		let averageCadence: UInt8?
		let maximumCadence: UInt8?
		let averagePower: Measurement<UnitPower>?
		let maximumPower: Measurement<UnitPower>?
		let ascent: Measurement<UnitLength>?
		let descent: Measurement<UnitLength>?
		let normalizedPower: Measurement<UnitPower>?
		let work: Measurement<UnitEnergy>?
		let calories: Measurement<UnitEnergy>?

		init(data: AGAccumulatorData, values: AGFitSummaryValues) {
			elapsedTime = Measurement(value: values.totalElapsedTime ?? data.totalTimeS, unit: .seconds)
			timerTime = Measurement(value: values.totalTimerTime ?? data.durationS, unit: .seconds)
			distance = (values.totalDistance ?? data.value(for: .distance, avgType: .last)).map { Measurement(value: $0, unit: .meters) }
			averageSpeed = (values.averageSpeed ?? data.value(for: .distance, avgType: .accumulationOverTime)).map { Measurement(value: $0, unit: .metersPerSecond) }
			maximumSpeed = data.value(for: .speed, avgType: .max).map { Measurement(value: $0, unit: .metersPerSecond) }
			averageHeartRate = data.value(for: .hr, avgType: .average).map { UInt8(clamping: Int($0.rounded())) }
			maximumHeartRate = data.value(for: .hr, avgType: .max).map { UInt8(clamping: Int($0.rounded())) }
			averageCadence = values.averageCadence.map { UInt8(clamping: Int($0.rounded(.down))) }
				?? data.value(for: .cadence, avgType: .average).map { UInt8(clamping: Int($0.rounded())) }
			maximumCadence = data.value(for: .cadence, avgType: .max).map { UInt8(clamping: Int($0.rounded())) }
			averagePower = data.value(for: .power, avgType: .average).map { Measurement(value: $0.rounded(), unit: .watts) }
			maximumPower = data.value(for: .power, avgType: .max).map { Measurement(value: $0, unit: .watts) }
			ascent = values.totalAscent.map { Measurement(value: $0.rounded(), unit: .meters) }
			descent = values.totalDescent.map { Measurement(value: $0.rounded(), unit: .meters) }
			normalizedPower = values.normalizedPower.map { Measurement(value: $0.rounded(), unit: .watts) }
			work = values.totalWork.map { Measurement(value: $0.rounded(), unit: .joules) }
			calories = values.totalCalories.map { Measurement(value: $0.rounded(), unit: .kilocalories) }
		}
	}
}
