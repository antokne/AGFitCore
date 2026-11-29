//
//  AGFitMessageKind.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation

/// The kind of a FIT message, for the messages that the app treats in a special way.
public enum AGFitMessageKind: Equatable, Sendable {
	case fileId
	case record
	/// A Paused Record (global message 65280). It has the Record layout.
	case pausedRecord
	case event
	case lap
	case session
	case activity
	case deviceInfo
	case course
	case coursePoint
	case segmentLap
	case heartRateZone
	case powerZone
	case userProfile
	case developerDataId
	case sport
	case workout
	case deviceSettings
	/// A message that the decoder does not know. It has only field numbers and raw values.
	case unknown
	/// A known message that is not in this list.
	case other
}
