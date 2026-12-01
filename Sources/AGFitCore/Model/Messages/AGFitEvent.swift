//
//  AGFitEvent.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

/// The typed message for an Event message (21).
public struct AGFitEvent: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not an Event message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .event else { return nil }
		self.message = message
	}
}

// MARK: - Fields for the message text

extension AGFitEvent {

	var timestamp: Date? {
		garmin.date(EventMesg.timestampFieldNum)
	}

	var event: AGFitEnumValue? {
		garmin.enumValue(EventMesg.eventFieldNum, name: AGFitGarminNames.event)
	}

	var eventType: AGFitEnumValue? {
		garmin.enumValue(EventMesg.eventTypeFieldNum, name: AGFitGarminNames.eventType)
	}

	var eventGroup: UInt8? {
		garmin.integer(EventMesg.eventGroupFieldNum, as: UInt8.self)
	}

	var frontGearNum: UInt8? {
		garmin.integer(EventMesg.frontGearNumFieldNum, as: UInt8.self)
	}

	var frontGear: UInt8? {
		garmin.integer(EventMesg.frontGearFieldNum, as: UInt8.self)
	}

	var rearGearNum: UInt8? {
		garmin.integer(EventMesg.rearGearNumFieldNum, as: UInt8.self)
	}

	var rearGear: UInt8? {
		garmin.integer(EventMesg.rearGearFieldNum, as: UInt8.self)
	}
}

// MARK: - Timer events

extension AGFitEvent {

	/// True for the timer event (event 0).
	var isTimer: Bool {
		garmin.integer(EventMesg.eventFieldNum, as: UInt8.self) == FITSwiftSDK.Event.timer.rawValue
	}


	/// The event type when it is start, stop or stop_all. Nil for other event types.
	var timerEventType: AGFitTimerEventType? {
		garmin.integer(EventMesg.eventTypeFieldNum, as: UInt8.self).flatMap(AGFitTimerEventType.init(rawValue:))
	}

	/// A new timer event. It copies the other fields (for example the event group) from `template`.
	static func timer(type: AGFitTimerEventType, date: Date, template: AGFitEvent?) -> AGFitEvent {
		let event = AGFitGarminMessage.new(.event)
		event.setDate(EventMesg.timestampFieldNum, date)
		event.setValue(EventMesg.eventFieldNum, FITSwiftSDK.Event.timer.rawValue)
		event.setValue(EventMesg.eventTypeFieldNum, type.rawValue)
		let message = AGFitMessage(event)
		if let template {
			message.copyFields(from: template.message, excluding: [253, 0, 1])
		}
		return AGFitEvent(newMessage: message)
	}


	/// The typed message of a new Event message.
	private init(newMessage message: AGFitMessage) {
		self.message = message
	}

}
