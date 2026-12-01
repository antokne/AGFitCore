//
//  AGFitTrim.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 2/12/26.
//

import Foundation

/// The result of `AGFitTrimmer.trim(messages:keepStart:keepEnd:)`.
public struct AGFitTrim {

	/// The new message list. Use `AGFitSummaryRebuilder` with `.recalculate` on it.
	public let messages: [AGFitMessage]

	/// The number of Records (20) that the trimmer deleted.
	public let removedRecordCount: Int

	/// The number of Paused Records (65280) that the trimmer deleted.
	public let removedPausedRecordCount: Int

	/// The number of Lap messages that the trimmer deleted.
	public let removedLapCount: Int

	/// The number of Session messages that the trimmer deleted.
	public let removedSessionCount: Int

	/// The number of timer Events that the trimmer deleted.
	public let removedTimerEventCount: Int

	/// The number of other messages that the trimmer deleted.
	public let removedOtherCount: Int

	/// The number of timer Events that the trimmer added.
	public let addedTimerEventCount: Int

	/// The Record distance in meters in the deleted parts.
	public let removedDistance: Double

	/// The time in seconds in the deleted parts, with pauses.
	public let removedDuration: TimeInterval
}
