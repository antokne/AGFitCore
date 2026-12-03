//
//  AGFitSummaryEdit.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 3/12/26.
//

import Foundation

/// The change to the Records before a summary rebuild.
public enum AGFitSummaryEdit: Sendable {
	/// No change. The rebuild must give the original values.
	case none
	/// A trim of the start or the end. See `AGFitTrimmer`.
	case trim
	/// A Paused Record conversion. See `AGFitPausedRecordConverter`.
	case conversion
}
