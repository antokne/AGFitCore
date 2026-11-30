//
//  AGFitSegmentLap.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK

/// The typed message for a Segment Lap message (142).
public struct AGFitSegmentLap: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let segmentLap: SegmentLapMessage?

	/// The typed message for `message`, or nil when it is not a Segment Lap message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .segmentLap else { return nil }
		self.message = message
		self.segmentLap = message.fitMessage as? SegmentLapMessage
	}

	/// Makes a new Segment Lap message.
	public init(
		startTime: Date? = nil,
		totalTimerTime: TimeInterval? = nil,
		totalDistance: Measurement<UnitLength>? = nil,
		name: String? = nil,
		uuid: String? = nil
	) {
		let segmentLap = SegmentLapMessage(startTime: startTime.map { FitTime(date: $0) },
										   totalTimerTime: totalTimerTime.map { Measurement(value: $0, unit: UnitDuration.seconds) },
										   totalDistance: totalDistance,
										   name: name,
										   uuid: uuid)
		self.message = AGFitMessage(segmentLap)
		self.segmentLap = segmentLap
	}
}
