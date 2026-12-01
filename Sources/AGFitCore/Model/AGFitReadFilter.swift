//
//  AGFitReadFilter.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation

/// The messages that a read keeps.
public enum AGFitReadFilter: Sendable {
	/// All messages, with Paused Records.
	case all
	/// Session, Lap and Device Info messages only.
	case summary
	/// Record messages only.
	case records

	/// The global message numbers that the read keeps. Nil keeps all messages.
	var messageNumbers: Set<UInt16>? {
		switch self {
		case .all: nil
		case .summary: [18, 19, 23]
		case .records: [20]
		}
	}
}
