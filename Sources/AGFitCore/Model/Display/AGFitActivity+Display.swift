//
//  AGFitActivity+Display.swift
//  AGFitCore
//
//  Moved from ActivityMessage+SpecificAdditions.swift (created by Antony Gardiner, 27/01/23).
//

import Foundation
import FitnessUnits

extension AGFitActivity: AGFitMessageDisplay {

	var messageName: String {
		"Activity"
	}

	var nameValues: [NameValueUnitType] {
		var result: [NameValueUnitType] = []

		if let timestamp = timestamp?.timeIntervalSince1970 {
			result.append(NameValueUnitType(name: "timestamp", value: "\(Int(timestamp))", unit: "s"))
		}
		if let totalTimerTime {
			result.append(NameValueUnitType(name: "total", value: formatter.formatDuration(duration: totalTimerTime.value)))
		}
		if let recordDate = localTimestamp {
			result.append(NameValueUnitType(name: "local time", value: "\(formatter.formatDate(date: recordDate, timeZone: .gmt)) \(formatter.formatTime(date: recordDate, timeZone: .gmt))"))
		}
		if let numberOfSessions {
			result.append(NameValueUnitType(name: "NoSessions", value: String(numberOfSessions)))
		}
		if let activity {
			result.append(NameValueUnitType(name: "Activity", value: String(activity.rawValue)))
		}
		if let event {
			result.append(NameValueUnitType(name: "event", value: event.name))
		}
		if let eventType {
			result.append(NameValueUnitType(name: "type", value: eventType.name))
		}
		if let eventGroup {
			result.append(NameValueUnitType(name: "group", value: String(eventGroup)))
		}

		return result
	}

	func specificMessageIsValid() -> Bool {

		if self.timestamp == nil {
			return false
		}

		return true
	}

	var specificInvalidReason: String {

		var message: String = ""

		if self.timestamp == nil {
			message += "Timestamp is not set. "
		}

		if self.totalTimerTime == nil {
			message += "Total time is not set. "
		}

		return message
	}

}
