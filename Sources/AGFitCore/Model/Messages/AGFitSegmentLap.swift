//
//  AGFitSegmentLap.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK

/// The typed message for a Segment Lap message (142).
public struct AGFitSegmentLap: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not a Segment Lap message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .segmentLap else { return nil }
		self.message = message
	}

	/// Makes a new Segment Lap message.
	public init(
		startTime: Date? = nil,
		totalTimerTime: TimeInterval? = nil,
		totalDistance: Measurement<UnitLength>? = nil,
		name: String? = nil,
		uuid: String? = nil
	) {
		let segmentLap = AGFitGarminMessage.new(.segmentLap)
		segmentLap.setDate(SegmentLapMesg.startTimeFieldNum, startTime)
		segmentLap.setValue(SegmentLapMesg.totalTimerTimeFieldNum, totalTimerTime)
		segmentLap.setValue(SegmentLapMesg.totalDistanceFieldNum, totalDistance?.converted(to: .meters).value)
		segmentLap.setValue(SegmentLapMesg.nameFieldNum, name)
		segmentLap.setValue(SegmentLapMesg.uuidFieldNum, uuid)
		self.message = AGFitMessage(segmentLap)
	}

}
