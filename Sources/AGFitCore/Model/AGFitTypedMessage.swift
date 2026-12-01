//
//  AGFitTypedMessage.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation

/// A typed message in `Model/Messages`. It wraps one `AGFitMessage` of its kind.
///
/// Each field of a typed message reads `garmin`, the Garmin FIT SDK message.
protocol AGFitTypedMessage {
	var message: AGFitMessage { get }
}

extension AGFitTypedMessage {
	/// The Garmin message that backs the message.
	var garmin: AGFitGarminMessage {
		message.garminMessage
	}
}
