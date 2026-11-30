//
//  AGFitTypedMessage.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation

/// A typed message in `Model/Messages`. It wraps one `AGFitMessage` of its kind.
///
/// Each field of a typed message reads the fork message first. When the Garmin backend decoded the file,
/// the fork message is nil and the field reads `garmin`. Phase 5 of the migration plan removes the fork part.
protocol AGFitTypedMessage {
	var message: AGFitMessage { get }
}

extension AGFitTypedMessage {
	/// The Garmin message, or nil when the fork decoded the message.
	var garmin: AGFitGarminMessage? {
		message.garminMessage
	}
}
