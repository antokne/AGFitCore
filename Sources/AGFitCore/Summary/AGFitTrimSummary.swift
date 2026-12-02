//
//  AGFitTrimSummary.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 2/12/26.
//

import Foundation

/// What a trim deletes and adds. `AGFitTrimmer.preview(messages:keepStart:keepEnd:)` gives it before the trim.
public struct AGFitTrimSummary: Equatable, Sendable {

	/// The number of Records (20) that the trim deletes.
	public let removedRecordCount: Int

	/// The number of Paused Records (65280) that the trim deletes.
	public let removedPausedRecordCount: Int

	/// The number of Lap messages that the trim deletes.
	public let removedLapCount: Int

	/// The number of Session messages that the trim deletes.
	public let removedSessionCount: Int

	/// The number of timer Events that the trim deletes.
	public let removedTimerEventCount: Int

	/// The number of other messages that the trim deletes.
	public let removedOtherCount: Int

	/// The number of timer Events that the trim adds.
	public let addedTimerEventCount: Int

	/// The Record distance in meters in the deleted parts.
	public let removedDistance: Double

	/// The time in seconds in the deleted parts, with pauses.
	public let removedDuration: TimeInterval
}
