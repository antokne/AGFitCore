//
//  AGFitActivity.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

/// The typed message for an Activity message (34).
public struct AGFitActivity: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not an Activity message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .activity else { return nil }
		self.message = message
	}
}

// MARK: - Fields for the message text

extension AGFitActivity {

	var timestamp: Date? {
		garmin.date(ActivityMesg.timestampFieldNum)
	}

	var totalTimerTime: Measurement<UnitDuration>? {
		garmin.measurement(ActivityMesg.totalTimerTimeFieldNum)
	}

	var localTimestamp: Date? {
		garmin.date(ActivityMesg.localTimestampFieldNum)
	}

	var numberOfSessions: UInt16? {
		garmin.integer(ActivityMesg.numSessionsFieldNum, as: UInt16.self)
	}

	var activity: AGFitEnumValue? {
		garmin.enumValue(ActivityMesg.typeFieldNum)
	}

	var event: AGFitEnumValue? {
		garmin.enumValue(ActivityMesg.eventFieldNum, name: AGFitGarminNames.event)
	}

	var eventType: AGFitEnumValue? {
		garmin.enumValue(ActivityMesg.eventTypeFieldNum, name: AGFitGarminNames.eventType)
	}

	var eventGroup: UInt8? {
		garmin.integer(ActivityMesg.eventGroupFieldNum, as: UInt8.self)
	}
}

// MARK: - Rebuild

extension AGFitActivity {
}

extension AGFitActivity {
	/// The typed message of a new Garmin message.
	init(newMessage message: AGFitMessage) {
		self.message = message
	}

}
