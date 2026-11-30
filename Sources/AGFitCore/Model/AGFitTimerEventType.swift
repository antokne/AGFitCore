//
//  AGFitTimerEventType.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol

/// The event type of a timer event.
public enum AGFitTimerEventType: Sendable {
	case start
	/// Stops the timer. For example, Wahoo devices use it.
	case stop
	/// Stops the timer. For example, Garmin devices use it.
	case stopAll

	/// The timer event type of a fork event type, or nil when it is not start, stop or stop_all.
	init?(_ eventType: EventType) {
		switch eventType {
		case .start: self = .start
		case .stop: self = .stop
		case .stopAll: self = .stopAll
		default: return nil
		}
	}

	/// The timer event type of a stored `event_type` value, or nil when it is not start (0), stop (1) or stop_all (4).
	init?(rawValue: UInt8) {
		switch rawValue {
		case 0: self = .start
		case 1: self = .stop
		case 4: self = .stopAll
		default: return nil
		}
	}

	/// The stored `event_type` value.
	var rawValue: UInt8 {
		switch self {
		case .start: 0
		case .stop: 1
		case .stopAll: 4
		}
	}

	var eventType: EventType {
		switch self {
		case .start: .start
		case .stop: .stop
		case .stopAll: .stopAll
		}
	}
}
