//
//  AGFitActivity.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

/// The typed message for an Activity message (34).
public struct AGFitActivity {
	public let message: AGFitMessage
	let activityMessage: ActivityMessage

	/// The typed message for `message`, or nil when it is not an Activity message.
	public init?(_ message: AGFitMessage) {
		guard let activityMessage = message.fitMessage as? ActivityMessage else { return nil }
		self.message = message
		self.activityMessage = activityMessage
	}
}

// MARK: - Fields for the message text

extension AGFitActivity {

	var timestamp: Date? {
		activityMessage.timeStamp?.recordDate
	}

	var totalTimerTime: Measurement<UnitDuration>? {
		activityMessage.totalTimerTime
	}

	var localTimestamp: Date? {
		activityMessage.localTimeStamp?.recordDate
	}

	var numberOfSessions: UInt16? {
		activityMessage.numberOfSessions
	}

	var activity: AGFitEnumValue? {
		activityMessage.activity.map { AGFitEnumValue(rawValue: Int($0.rawValue)) }
	}

	var event: AGFitEnumValue? {
		activityMessage.event.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.name) }
	}

	var eventType: AGFitEnumValue? {
		activityMessage.eventType.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.name) }
	}

	var eventGroup: UInt8? {
		activityMessage.eventGroup
	}
}

// MARK: - Rebuild

extension AGFitActivity {

	init(_ activityMessage: ActivityMessage) {
		self.message = AGFitMessage(activityMessage)
		self.activityMessage = activityMessage
	}
}
