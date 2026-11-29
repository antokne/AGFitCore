//
//  AGFitEvent.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

/// The typed message for an Event message (21).
public struct AGFitEvent {
	public let message: AGFitMessage
	let eventMessage: EventMessage

	/// The typed message for `message`, or nil when it is not an Event message.
	public init?(_ message: AGFitMessage) {
		guard let eventMessage = message.fitMessage as? EventMessage else { return nil }
		self.message = message
		self.eventMessage = eventMessage
	}
}

// MARK: - Fields for the message text

extension AGFitEvent {

	var timestamp: Date? {
		eventMessage.timeStamp?.recordDate
	}

	var event: AGFitEnumValue? {
		eventMessage.event.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.name) }
	}

	var eventType: AGFitEnumValue? {
		eventMessage.eventType.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.name) }
	}

	var eventGroup: UInt8? {
		eventMessage.eventGroup
	}

	var frontGearNum: UInt8? {
		eventMessage.frontGearNum
	}

	var frontGear: UInt8? {
		eventMessage.frontGear
	}

	var rearGearNum: UInt8? {
		eventMessage.rearGearNum
	}

	var rearGear: UInt8? {
		eventMessage.rearGear
	}
}

// MARK: - Timer events

extension AGFitEvent {

	init(_ eventMessage: EventMessage) {
		self.message = AGFitMessage(eventMessage)
		self.eventMessage = eventMessage
	}

	/// True for the timer event (event 0).
	var isTimer: Bool {
		eventMessage.event == .timer
	}

	/// The event type when it is start, stop or stop_all. Nil for other event types.
	var timerEventType: AGFitTimerEventType? {
		eventMessage.eventType.flatMap(AGFitTimerEventType.init)
	}

	/// A new timer event. It copies the other fields (for example the event group) from `template`.
	static func timer(type: AGFitTimerEventType, date: Date, template: AGFitEvent?) -> AGFitEvent {
		let event = AGFitEvent(EventMessage(timeStamp: FitTime(date: date), event: .timer, eventType: type.eventType))
		if let template {
			event.message.copyFields(from: template.message, excluding: [253, 0, 1])
		}
		return event
	}
}
