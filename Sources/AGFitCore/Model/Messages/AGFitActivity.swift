//
//  AGFitActivity.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

/// The typed message for an Activity message (34).
public struct AGFitActivity: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let activityMessage: ActivityMessage?

	/// The typed message for `message`, or nil when it is not an Activity message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .activity else { return nil }
		self.message = message
		self.activityMessage = message.fitMessage as? ActivityMessage
	}
}

// MARK: - Fields for the message text

extension AGFitActivity {

	var timestamp: Date? {
		activityMessage?.timeStamp?.recordDate ?? garmin?.date(ActivityMesg.timestampFieldNum)
	}

	var totalTimerTime: Measurement<UnitDuration>? {
		activityMessage?.totalTimerTime ?? garmin?.measurement(ActivityMesg.totalTimerTimeFieldNum)
	}

	var localTimestamp: Date? {
		activityMessage?.localTimeStamp?.recordDate ?? garmin?.date(ActivityMesg.localTimestampFieldNum)
	}

	var numberOfSessions: UInt16? {
		activityMessage?.numberOfSessions ?? garmin?.integer(ActivityMesg.numSessionsFieldNum, as: UInt16.self)
	}

	var activity: AGFitEnumValue? {
		activityMessage?.activity.map { AGFitEnumValue(rawValue: Int($0.rawValue)) } ?? garmin?.enumValue(ActivityMesg.typeFieldNum)
	}

	var event: AGFitEnumValue? {
		activityMessage?.event.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.name) } ?? garmin?.enumValue(ActivityMesg.eventFieldNum, name: AGFitGarminNames.event)
	}

	var eventType: AGFitEnumValue? {
		activityMessage?.eventType.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.name) } ?? garmin?.enumValue(ActivityMesg.eventTypeFieldNum, name: AGFitGarminNames.eventType)
	}

	var eventGroup: UInt8? {
		activityMessage?.eventGroup ?? garmin?.integer(ActivityMesg.eventGroupFieldNum, as: UInt8.self)
	}
}

// MARK: - Rebuild

extension AGFitActivity {

	init(_ activityMessage: ActivityMessage) {
		self.message = AGFitMessage(activityMessage)
		self.activityMessage = activityMessage
	}
}

extension AGFitActivity {
	/// The typed message of a new Garmin message.
	init(newMessage message: AGFitMessage) {
		self.message = message
		self.activityMessage = nil
	}
}
