//
//  AGFitPausedRecordConversion+Fork.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
@testable import AGFitCore

extension AGFitPausedRecordConversion {
	/// The fork messages that back `messages`. The converter tests check the fork fields.
	var fitMessages: [FitMessage] {
		messages.fitMessages
	}
}
