//
//  AGFitEvent.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

/// A typed view of a Event message (21).
public struct AGFitEvent {
	public let message: AGFitMessage
	let eventMessage: EventMessage

	/// The typed view of `message`, or nil when it is not a Event message.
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
