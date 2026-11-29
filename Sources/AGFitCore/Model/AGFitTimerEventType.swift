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

	var eventType: EventType {
		switch self {
		case .start: .start
		case .stop: .stop
		case .stopAll: .stopAll
		}
	}
}
