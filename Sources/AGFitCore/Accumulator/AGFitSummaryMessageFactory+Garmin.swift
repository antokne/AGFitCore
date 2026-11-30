//
//  AGFitSummaryMessageFactory+Garmin.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import AGCore
import FITSwiftSDK

/// The Lap, Session and Activity messages of the Garmin backend (migration plan, Phase 4).
///
/// The messages have the same fields as the fork messages, with one change: the speed is in the standard fields
/// and in the enhanced fields. The fork writes only the enhanced fields. The summary rebuilder removes each field
/// that the original message does not have.
extension AGFitSummaryMessageFactory {

	/// The field numbers that are different in a Lap and a Session message.
	private struct SummaryFields {
		let averageSpeed: UInt8
		let maximumSpeed: UInt8
		let enhancedAverageSpeed: UInt8
		let enhancedMaximumSpeed: UInt8
		let averageHeartRate: UInt8
		let maximumHeartRate: UInt8
		let averageCadence: UInt8
		let maximumCadence: UInt8
		let averagePower: UInt8
		let maximumPower: UInt8
		let totalAscent: UInt8
		let totalDescent: UInt8
		let normalizedPower: UInt8
		let totalWork: UInt8

		static let lap = SummaryFields(averageSpeed: LapMesg.avgSpeedFieldNum,
									   maximumSpeed: LapMesg.maxSpeedFieldNum,
									   enhancedAverageSpeed: LapMesg.enhancedAvgSpeedFieldNum,
									   enhancedMaximumSpeed: LapMesg.enhancedMaxSpeedFieldNum,
									   averageHeartRate: LapMesg.avgHeartRateFieldNum,
									   maximumHeartRate: LapMesg.maxHeartRateFieldNum,
									   averageCadence: LapMesg.avgCadenceFieldNum,
									   maximumCadence: LapMesg.maxCadenceFieldNum,
									   averagePower: LapMesg.avgPowerFieldNum,
									   maximumPower: LapMesg.maxPowerFieldNum,
									   totalAscent: LapMesg.totalAscentFieldNum,
									   totalDescent: LapMesg.totalDescentFieldNum,
									   normalizedPower: LapMesg.normalizedPowerFieldNum,
									   totalWork: LapMesg.totalWorkFieldNum)

		static let session = SummaryFields(averageSpeed: SessionMesg.avgSpeedFieldNum,
										   maximumSpeed: SessionMesg.maxSpeedFieldNum,
										   enhancedAverageSpeed: SessionMesg.enhancedAvgSpeedFieldNum,
										   enhancedMaximumSpeed: SessionMesg.enhancedMaxSpeedFieldNum,
										   averageHeartRate: SessionMesg.avgHeartRateFieldNum,
										   maximumHeartRate: SessionMesg.maxHeartRateFieldNum,
										   averageCadence: SessionMesg.avgCadenceFieldNum,
										   maximumCadence: SessionMesg.maxCadenceFieldNum,
										   averagePower: SessionMesg.avgPowerFieldNum,
										   maximumPower: SessionMesg.maxPowerFieldNum,
										   totalAscent: SessionMesg.totalAscentFieldNum,
										   totalDescent: SessionMesg.totalDescentFieldNum,
										   normalizedPower: SessionMesg.normalizedPowerFieldNum,
										   totalWork: SessionMesg.totalWorkFieldNum)
	}

	func garminLap(date: Date, data: AGAccumulatorData, totals: Totals) -> AGFitLap {
		let message = Self.newMessage(name: "Lap", number: MesgNum.lap.rawValue)
		message.setValue(LapMesg.timestampFieldNum, AGFitGarminValue.fitTime(date))
		message.setValue(LapMesg.eventFieldNum, FITSwiftSDK.Event.lap.rawValue)
		message.setValue(LapMesg.eventTypeFieldNum, FITSwiftSDK.EventType.stop.rawValue)
		message.setValue(LapMesg.startTimeFieldNum, AGFitGarminValue.fitTime(data.startDate))
		Self.setStartPosition(message, data: data, latitude: LapMesg.startPositionLatFieldNum, longitude: LapMesg.startPositionLongFieldNum)
		message.setValue(LapMesg.totalElapsedTimeFieldNum, totals.elapsedTime.converted(to: .seconds).value)
		message.setValue(LapMesg.totalTimerTimeFieldNum, totals.timerTime.converted(to: .seconds).value)
		message.setValue(LapMesg.totalDistanceFieldNum, totals.distance?.converted(to: .meters).value)
		message.setValue(LapMesg.totalCaloriesFieldNum, totals.calories?.converted(to: .kilocalories).value)
		Self.setTotals(message, totals: totals, fields: .lap)
		return AGFitLap(newMessage: AGFitMessage(message))
	}

	func garminSession(date: Date,
					   data: AGAccumulatorData,
					   numberOfLaps: UInt16,
					   totals: Totals,
					   values: AGFitSummaryValues) -> AGFitSession {
		let message = Self.newMessage(name: "Session", number: MesgNum.session.rawValue)
		message.setValue(SessionMesg.timestampFieldNum, AGFitGarminValue.fitTime(date))
		message.setValue(SessionMesg.eventFieldNum, FITSwiftSDK.Event.session.rawValue)
		message.setValue(SessionMesg.eventTypeFieldNum, FITSwiftSDK.EventType.stop.rawValue)
		message.setValue(SessionMesg.startTimeFieldNum, AGFitGarminValue.fitTime(data.startDate))
		Self.setStartPosition(message, data: data, latitude: SessionMesg.startPositionLatFieldNum, longitude: SessionMesg.startPositionLongFieldNum)
		message.setValue(SessionMesg.sportFieldNum, sport.rawValue)
		message.setValue(SessionMesg.subSportFieldNum, subSport.rawValue)
		message.setValue(SessionMesg.totalElapsedTimeFieldNum, totals.elapsedTime.converted(to: .seconds).value)
		message.setValue(SessionMesg.totalTimerTimeFieldNum, totals.timerTime.converted(to: .seconds).value)
		message.setValue(SessionMesg.totalDistanceFieldNum, totals.distance?.converted(to: .meters).value)
		message.setValue(SessionMesg.totalCaloriesFieldNum, totals.calories?.converted(to: .kilocalories).value)
		message.setValue(SessionMesg.numLapsFieldNum, numberOfLaps)
		Self.setTotals(message, totals: totals, fields: .session)
		message.setValue(SessionMesg.thresholdPowerFieldNum, values.thresholdPower)
		message.setValue(SessionMesg.trainingStressScoreFieldNum, values.trainingStressScore)
		message.setValue(SessionMesg.intensityFactorFieldNum, values.intensityFactor)
		return AGFitSession(newMessage: AGFitMessage(message))
	}

	func garminActivity(date: Date, localDate: Date, totalTimerTime: TimeInterval, numberOfSessions: UInt16) -> AGFitActivity {
		let message = Self.newMessage(name: "Activity", number: MesgNum.activity.rawValue)
		message.setValue(ActivityMesg.timestampFieldNum, AGFitGarminValue.fitTime(date))
		message.setValue(ActivityMesg.totalTimerTimeFieldNum, totalTimerTime)
		message.setValue(ActivityMesg.numSessionsFieldNum, numberOfSessions)
		message.setValue(ActivityMesg.typeFieldNum, FITSwiftSDK.Activity.manual.rawValue)
		message.setValue(ActivityMesg.eventFieldNum, FITSwiftSDK.Event.activity.rawValue)
		message.setValue(ActivityMesg.eventTypeFieldNum, FITSwiftSDK.EventType.stop.rawValue)
		// The local time is counted from the FIT epoch with no change for the time zone, as the fork writes it.
		message.setValue(ActivityMesg.localTimestampFieldNum, AGFitGarminValue.fitTime(localDate))
		return AGFitActivity(newMessage: AGFitMessage(message))
	}

	// MARK: - Helpers

	private static func newMessage(name: String, number: UInt16) -> AGFitGarminMessage {
		AGFitGarminMessage(newMessage: Factory.createDefaultMesg(mesgName: name, mesgNum: number))
	}

	private static func setStartPosition(_ message: AGFitGarminMessage, data: AGAccumulatorData, latitude: UInt8, longitude: UInt8) {
		guard let coordinate = startCoordinate(data: data) else { return }
		message.setValue(latitude, (coordinate.latitude / AGFitGarminUnits.degreesPerSemicircle).rounded())
		message.setValue(longitude, (coordinate.longitude / AGFitGarminUnits.degreesPerSemicircle).rounded())
	}

	private static func setTotals(_ message: AGFitGarminMessage, totals: Totals, fields: SummaryFields) {
		let averageSpeed = totals.averageSpeed?.converted(to: .metersPerSecond).value
		let maximumSpeed = totals.maximumSpeed?.converted(to: .metersPerSecond).value
		message.setValue(fields.averageSpeed, averageSpeed)
		message.setValue(fields.maximumSpeed, maximumSpeed)
		message.setValue(fields.enhancedAverageSpeed, averageSpeed)
		message.setValue(fields.enhancedMaximumSpeed, maximumSpeed)
		message.setValue(fields.averageHeartRate, totals.averageHeartRate)
		message.setValue(fields.maximumHeartRate, totals.maximumHeartRate)
		message.setValue(fields.averageCadence, totals.averageCadence)
		message.setValue(fields.maximumCadence, totals.maximumCadence)
		message.setValue(fields.averagePower, totals.averagePower?.converted(to: .watts).value)
		message.setValue(fields.maximumPower, totals.maximumPower?.converted(to: .watts).value)
		message.setValue(fields.totalAscent, totals.ascent?.converted(to: .meters).value)
		message.setValue(fields.totalDescent, totals.descent?.converted(to: .meters).value)
		message.setValue(fields.normalizedPower, totals.normalizedPower?.converted(to: .watts).value)
		message.setValue(fields.totalWork, totals.work?.converted(to: .joules).value)
	}
}
