//
//  AGFitEvent.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

/// The typed message for an Event message (21).
public struct AGFitEvent: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let eventMessage: EventMessage?

	/// The typed message for `message`, or nil when it is not an Event message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .event else { return nil }
		self.message = message
		self.eventMessage = message.fitMessage as? EventMessage
	}
}

// MARK: - Fields for the message text

extension AGFitEvent {

	var timestamp: Date? {
		eventMessage?.timeStamp?.recordDate ?? garmin?.date(EventMesg.timestampFieldNum)
	}

	var event: AGFitEnumValue? {
		eventMessage?.event.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.name) } ?? garmin?.enumValue(EventMesg.eventFieldNum, name: AGFitGarminNames.event)
	}

	var eventType: AGFitEnumValue? {
		eventMessage?.eventType.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.name) } ?? garmin?.enumValue(EventMesg.eventTypeFieldNum, name: AGFitGarminNames.eventType)
	}

	var eventGroup: UInt8? {
		eventMessage?.eventGroup ?? garmin?.integer(EventMesg.eventGroupFieldNum, as: UInt8.self)
	}

	var frontGearNum: UInt8? {
		eventMessage?.frontGearNum ?? garmin?.integer(EventMesg.frontGearNumFieldNum, as: UInt8.self)
	}

	var frontGear: UInt8? {
		eventMessage?.frontGear ?? garmin?.integer(EventMesg.frontGearFieldNum, as: UInt8.self)
	}

	var rearGearNum: UInt8? {
		eventMessage?.rearGearNum ?? garmin?.integer(EventMesg.rearGearNumFieldNum, as: UInt8.self)
	}

	var rearGear: UInt8? {
		eventMessage?.rearGear ?? garmin?.integer(EventMesg.rearGearFieldNum, as: UInt8.self)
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
		if let eventMessage {
			return eventMessage.event == .timer
		}
		return garmin?.integer(EventMesg.eventFieldNum, as: UInt8.self) == FITSwiftSDK.Event.timer.rawValue
	}

	/// The event type when it is start, stop or stop_all. Nil for other event types.
	var timerEventType: AGFitTimerEventType? {
		eventMessage?.eventType.flatMap(AGFitTimerEventType.init) ?? garmin?.integer(EventMesg.eventTypeFieldNum, as: UInt8.self).flatMap(AGFitTimerEventType.init(rawValue:))
	}

	/// A new timer event. It copies the other fields (for example the event group) from `template`.
	///
	/// - Parameter backend: The backend of the new message. A template sets the backend: the new event uses the backend of the template.
	static func timer(type: AGFitTimerEventType,
					  date: Date,
					  template: AGFitEvent?,
					  backend: AGFitBackend = .fitDataProtocol) -> AGFitEvent {
		let event: AGFitEvent
		switch template?.message.backend ?? backend {
		case .fitDataProtocol:
			event = AGFitEvent(EventMessage(timeStamp: FitTime(date: date), event: .timer, eventType: type.eventType))
		case .garmin:
			let mesg = Factory.createDefaultMesg(mesgName: "Event", mesgNum: MesgNum.event.rawValue)
			let garminMessage = AGFitGarminMessage(newMessage: mesg)
			garminMessage.setValue(EventMesg.timestampFieldNum, AGFitGarminValue.fitTime(date))
			garminMessage.setValue(EventMesg.eventFieldNum, FITSwiftSDK.Event.timer.rawValue)
			garminMessage.setValue(EventMesg.eventTypeFieldNum, type.rawValue)
			let message = AGFitMessage(garminMessage)
			event = AGFitEvent(message: message)
		}
		if let template {
			event.message.copyFields(from: template.message, excluding: [253, 0, 1])
		}
		return event
	}

	/// The typed message of a new Garmin Event message.
	private init(message: AGFitMessage) {
		self.message = message
		self.eventMessage = nil
	}
}
