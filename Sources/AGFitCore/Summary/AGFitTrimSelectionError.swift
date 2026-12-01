//
//  AGFitTrimSelectionError.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 2/12/26.
//

import Foundation

/// Why a trim is not possible.
public enum AGFitTrimSelectionError: Error, Equatable {
	/// The message at the index is not a Record (20). A trim point must be a Record.
	case notARecord(index: Int)
	/// The first kept Record is not before the last kept Record.
	case emptyRange
	/// The trim keeps fewer than 2 Records.
	case tooFewRecords
	/// The trim keeps all Records, so nothing changes.
	case nothingToTrim

	/// A short text for the status bar.
	public var reason: String {
		switch self {
		case .notARecord:
			return "Select one Record (not a Paused Record) as the trim point."
		case .emptyRange:
			return "The first kept record must be before the last kept record."
		case .tooFewRecords:
			return "A trim must keep at least 2 records."
		case .nothingToTrim:
			return "Select a record that is not the first or the last record."
		}
	}
}
