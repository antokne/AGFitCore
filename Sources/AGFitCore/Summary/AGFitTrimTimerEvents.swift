//
//  AGFitTrimTimerEvents.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 2/12/26.
//

import Foundation

/// The timer Event changes of a trim (step 3 in `AGFitTrimmer`).
struct AGFitTrimTimerEvents {

	/// The new timer start Event at the first kept Record. Nil when the start is not trimmed.
	let start: AGFitMessage?

	/// The new timer stop Event at the last kept Record.
	/// Nil when the end is not trimmed, or when the timer is already stopped there.
	let stop: AGFitMessage?

	/// The index of the original start Event that ended a pause at the first kept Record.
	/// The trim deletes it, because the pause now ends at the trim point. Nil when there is no such pause.
	let deletedResume: Int?

	/// The number of new timer Events.
	var addedCount: Int {
		(start == nil ? 0 : 1) + (stop == nil ? 0 : 1)
	}
}
