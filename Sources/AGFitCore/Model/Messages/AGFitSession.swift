//
//  AGFitSession.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Session message (18).
public struct AGFitSession: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let session: SessionMessage?

	/// The typed message for `message`, or nil when it is not a Session message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .session else { return nil }
		self.message = message
		self.session = message.fitMessage as? SessionMessage
	}

	/// Makes a new Session message.
	///
	/// - Parameters:
	///   - averagePower: The power values are in watts.
	public init(
		startTime: Date? = nil,
		sport: AGFitSport? = nil,
		totalTimerTime: TimeInterval? = nil,
		totalDistance: Measurement<UnitLength>? = nil,
		totalCalories: Measurement<UnitEnergy>? = nil,
		averageSpeed: Measurement<UnitSpeed>? = nil,
		maximumSpeed: Measurement<UnitSpeed>? = nil,
		averageHeartRate: UInt8? = nil,
		maximumHeartRate: UInt8? = nil,
		averageCadence: UInt8? = nil,
		maximumCadence: UInt8? = nil,
		averagePower: Double? = nil,
		maximumPower: Double? = nil,
		totalAscent: Measurement<UnitLength>? = nil,
		totalDescent: Measurement<UnitLength>? = nil,
		normalizedPower: Double? = nil,
		thresholdPower: Double? = nil,
		totalWork: Measurement<UnitEnergy>? = nil
	) {
		let session = SessionMessage(startTime: startTime.map { FitTime(date: $0) },
									 sport: sport?.sport,
									 totalTimerTime: totalTimerTime.map { Measurement(value: $0, unit: UnitDuration.seconds) },
									 totalDistance: totalDistance,
									 totalCalories: totalCalories,
									 averageSpeed: averageSpeed,
									 maximumSpeed: maximumSpeed,
									 averageHeartRate: averageHeartRate,
									 maximumHeartRate: maximumHeartRate,
									 averageCadence: averageCadence,
									 maximumCadence: maximumCadence,
									 averagePower: averagePower.map(Self.watts),
									 maximumPower: maximumPower.map(Self.watts),
									 totalAscent: totalAscent,
									 totalDescent: totalDescent,
									 normalizedPower: normalizedPower.map(Self.watts),
									 thresholdPower: thresholdPower.map(Self.watts),
									 totalWork: totalWork)
		self.message = AGFitMessage(session)
		self.session = session
	}

	private static func watts(_ value: Double) -> Measurement<UnitPower> {
		Measurement(value: value, unit: UnitPower.watts)
	}
}

// MARK: - Rebuild

extension AGFitSession {

	init(_ session: SessionMessage) {
		self.message = AGFitMessage(session)
		self.session = session
	}

	/// The sport, or nil when the message has no sport.
	var sportType: AGFitSport? {
		session?.sport.map { AGFitSport(rawValue: $0.rawValue) } ?? garmin?.integer(SessionMesg.sportFieldNum, as: UInt8.self).map(AGFitSport.init(rawValue:))
	}

	/// The sub sport, or nil when the message has no sub sport.
	var subSportType: AGFitSubSport? {
		session?.subSport.map { AGFitSubSport(rawValue: $0.rawValue) } ?? garmin?.integer(SessionMesg.subSportFieldNum, as: UInt8.self).map(AGFitSubSport.init(rawValue:))
	}

	/// Moves the speed values from the enhanced fields (124, 125) to the standard fields (14, 15).
	func moveSpeedToStandardFields() {
		session?.moveSpeedToStandardFields()
		for (enhanced, standard) in [(SessionMesg.enhancedAvgSpeedFieldNum, SessionMesg.avgSpeedFieldNum), (SessionMesg.enhancedMaxSpeedFieldNum, SessionMesg.maxSpeedFieldNum)] {
			garmin?.moveValue(from: enhanced, to: standard)
		}
	}
}

extension AGFitSession {
	/// The typed message of a new Garmin message.
	init(newMessage message: AGFitMessage) {
		self.message = message
		self.session = nil
	}
}
