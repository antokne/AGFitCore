//
//  AGFitTrimCounts.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 2/12/26.
//

import Foundation

/// The deleted messages of a trim, by type.
struct AGFitTrimCounts {
	let records: Int
	let pausedRecords: Int
	let laps: Int
	let sessions: Int
	let timerEvents: Int
	let others: Int

	/// Counts the messages by type.
	init(_ messages: [AGFitMessage]) {
		records = messages.filter { $0.kind == .record }.count
		pausedRecords = messages.filter { $0.kind == .pausedRecord }.count
		laps = messages.filter { $0.kind == .lap }.count
		sessions = messages.filter { $0.kind == .session }.count
		timerEvents = messages.filter(\.isTimerEvent).count
		others = messages.count - records - pausedRecords - laps - sessions - timerEvents
	}
}
