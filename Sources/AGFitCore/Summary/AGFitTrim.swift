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

	/// What the trim deleted and added.
	public let summary: AGFitTrimSummary
}
