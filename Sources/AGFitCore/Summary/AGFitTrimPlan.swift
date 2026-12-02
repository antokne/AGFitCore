//
//  AGFitTrimPlan.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 2/12/26.
//

import Foundation

/// The decisions of a trim, before it changes messages.
struct AGFitTrimPlan {
	let context: AGFitTrimContext
	let events: AGFitTrimTimerEvents
	/// For each message, true when the trim keeps it.
	let keep: [Bool]
	let summary: AGFitTrimSummary
}
