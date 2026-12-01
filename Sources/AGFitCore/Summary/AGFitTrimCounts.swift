//
//  AGFitTrimCounts.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 2/12/26.
//

import Foundation

/// The deleted messages of a trim, by type.
struct AGFitTrimCounts {
	var records = 0
	var pausedRecords = 0
	var laps = 0
	var sessions = 0
	var timerEvents = 0
	var others = 0

	mutating func add(_ message: AGFitMessage) {
		switch message.kind {
		case .record: records += 1
		case .pausedRecord: pausedRecords += 1
		case .lap: laps += 1
		case .session: sessions += 1
		case _ where message.isTimerEvent: timerEvents += 1
		default: others += 1
		}
	}
}
