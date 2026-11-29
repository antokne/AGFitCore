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

	var eventType: EventType {
		switch self {
		case .start: .start
		case .stop: .stop
		case .stopAll: .stopAll
		}
	}
}
