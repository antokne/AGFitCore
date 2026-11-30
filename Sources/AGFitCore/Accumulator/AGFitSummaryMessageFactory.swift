//
//  AGFitSummaryMessageFactory.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 28/11/26.
//

import Foundation
import AGCore
import FitDataProtocol
import AntMessageProtocol

/// Values that replace the values the factory calculates from accumulator data.
///
/// The accumulator does not calculate these values exactly, or cannot calculate them at all.
/// A nil value means "use the accumulator value", or "leave the field out" when the accumulator has no value.
public struct AGFitSummaryValues {
	public var totalElapsedTime: TimeInterval?
	public var totalTimerTime: TimeInterval?
	public var totalDistance: Double?
	public var averageSpeed: Double?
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
/// The factory is the part of the summary code that makes backend messages. The other summary code uses only the model types.
public struct AGFitSummaryMessageFactory {

	public var sport: AGFitSport
	public var subSport: AGFitSubSport

	/// Developer field descriptions. The factory adds the radar count developer fields when a description exists.
	/// The Garmin backend does not add them: only a new recording has them, and a new recording uses the fork.
	public var fieldDescriptions: [AGFitFieldDescription]

	/// The backend of the new messages. The summary rebuilder uses the backend of the file.
	public var backend: AGFitBackend

	public init(sport: AGFitSport,
				subSport: AGFitSubSport,
				fieldDescriptions: [AGFitFieldDescription] = [],
				backend: AGFitBackend = .fitDataProtocol) {
		self.sport = sport
		self.subSport = subSport
		self.fieldDescriptions = fieldDescriptions
		self.backend = backend
	}

	// MARK: - Lap

	/// Makes a Lap message.
	/// - Parameters:
	///   - date: The lap end time (the message timestamp).
	///   - lapData: The accumulator data of the lap.
	///   - values: Values that replace the accumulator values.
	/// - Returns: The Lap message.
	public func lap(date: Date, lapData: AGAccumulatorData, values: AGFitSummaryValues = AGFitSummaryValues()) -> AGFitLap {
		let totals = Totals(data: lapData, values: values)
		if backend == .garmin {
			return garminLap(date: date, data: lapData, totals: totals)
		}

		let lapMessage = LapMessage(timeStamp: FitTime(date: date),
									event: Event.lap,
									eventType: EventType.stop,
									startTime: FitTime(date: lapData.startDate),
									startPosition: Self.startPosition(data: lapData),
									totalElapsedTime: totals.elapsedTime,
									totalTimerTime: totals.timerTime,
									totalDistance: totals.distance,
									totalCalories: totals.calories,
									averageSpeed: totals.averageSpeed,
									maximumSpeed: totals.maximumSpeed,
									averageHeartRate: totals.averageHeartRate,
									maximumHeartRate: totals.maximumHeartRate,
									averageCadence: totals.averageCadence,
									maximumCadence: totals.maximumCadence,
									averagePower: totals.averagePower,
									maximumPower: totals.maximumPower,
									totalAscent: totals.ascent,
									totalDescent: totals.descent,
									normalizedPower: totals.normalizedPower,
									totalWork: totals.work)

		for field in fieldDescriptions.fields(for: LapMessage.globalMessageNumber()) {
			switch field.definitionNumber {
			case AGFitDeveloperData.RadarCountLapFieldId:
				if let doubleValue = lapData.value(for: .radarTargetTotalCount, avgType: .last) {
					if let description = field.fieldDescription {
						lapMessage.addDeveloperData(value: UInt16(doubleValue), fieldDescription: description)
					}
				}
			default:
				break
			}
		}

		return AGFitLap(lapMessage)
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
		let totals = Totals(data: sessionData, values: values)
		if backend == .garmin {
			return garminSession(date: date, data: sessionData, numberOfLaps: numberOfLaps, totals: totals, values: values)
		}

		let sessionMessage = SessionMessage(timeStamp: FitTime(date: date),
											event: Event.session,
											eventType: EventType.stop,
											startTime: FitTime(date: sessionData.startDate),
											startPosition: Self.startPosition(data: sessionData),
											sport: sport.sport,
											subSport: subSport.subSport,
											totalElapsedTime: totals.elapsedTime,
											totalTimerTime: totals.timerTime,
											totalDistance: totals.distance,
											totalCalories: totals.calories,
											averageSpeed: totals.averageSpeed,
											maximumSpeed: totals.maximumSpeed,
											averageHeartRate: totals.averageHeartRate,
											maximumHeartRate: totals.maximumHeartRate,
											averageCadence: totals.averageCadence,
											maximumCadence: totals.maximumCadence,
											averagePower: totals.averagePower,
											maximumPower: totals.maximumPower,
											totalAscent: totals.ascent,
											totalDescent: totals.descent,
											numberOfLaps: numberOfLaps,
											normalizedPower: totals.normalizedPower,
											thresholdPower: values.thresholdPower.map { Measurement(value: $0, unit: UnitPower.watts) },
											totalWork: totals.work)

		sessionMessage.setTrainingStressScore(values.trainingStressScore)
		sessionMessage.setIntensityFactor(values.intensityFactor)

		for field in fieldDescriptions.fields(for: SessionMessage.globalMessageNumber()) {
			switch field.definitionNumber {
			case AGFitDeveloperData.RadarCountSessionFieldId:
				if let doubleValue = sessionData.value(for: .radarTargetTotalCount, avgType: .last) {
					if let description = field.fieldDescription {
						sessionMessage.addDeveloperData(value: UInt16(doubleValue), fieldDescription: description)
					}
				}
			default:
				break
			}
		}

		return AGFitSession(sessionMessage)
	}

	// MARK: - Activity

	/// Makes an Activity message.
	/// - Parameters:
	///   - date: The activity end time (the message timestamp).
	///   - totalTimerTime: The timer time of all sessions.
	///   - numberOfSessions: The number of sessions.
	/// - Returns: The Activity message.
	public func activity(date: Date, totalTimerTime: TimeInterval, numberOfSessions: UInt16 = 1) -> AGFitActivity {
		let startDateLocal = Calendar.gmt.dateBySettingTimeFrom(timeZone: TimeZone.current, of: date) ?? date
		if backend == .garmin {
			return garminActivity(date: date, localDate: startDateLocal, totalTimerTime: totalTimerTime, numberOfSessions: numberOfSessions)
		}

		return AGFitActivity(ActivityMessage(timeStamp: FitTime(date: date),
							   totalTimerTime: Measurement(value: totalTimerTime, unit: UnitDuration.seconds),
							   localTimeStamp: FitTime(date: startDateLocal, isLocal: false),
							   numberOfSessions: numberOfSessions,
							   activity: Activity.manual,
							   event: Event.activity,
							   eventType: EventType.stop))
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

	private static func startPosition(data: AGAccumulatorData) -> Position? {
		guard let lat = data.value(for: .latitude, avgType: .first),
			  let lng = data.value(for: .longitude, avgType: .first) else {
			return nil
		}
		return Position(latitude: Measurement(value: lat, unit: UnitAngle.degrees),
						longitude: Measurement(value: lng, unit: UnitAngle.degrees))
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
			averageCadence = data.value(for: .cadence, avgType: .average).map { UInt8(clamping: Int($0.rounded())) }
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
