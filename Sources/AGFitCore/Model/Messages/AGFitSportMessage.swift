//
//  AGFitSportMessage.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Sport message (12).
public struct AGFitSportMessage: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not a Sport message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .sport else { return nil }
		self.message = message
	}
}

// MARK: - Fields for the message text

extension AGFitSportMessage {

	var name: String? {
		garmin.string(SportMesg.nameFieldNum)
	}

	var sport: AGFitEnumValue? {
		garmin.enumValue(SportMesg.sportFieldNum, name: AGFitGarminNames.sport)
	}

	var subSport: AGFitEnumValue? {
		garmin.enumValue(SportMesg.subSportFieldNum, name: AGFitGarminNames.subSport)
	}
}

// MARK: - New recordings

extension AGFitSportMessage {

	/// Makes a Sport message.
	init(name: String?, sport: AGFitSport, subSport: AGFitSubSport) {
		let sportMessage = AGFitGarminMessage.new(.sport)
		sportMessage.setValue(SportMesg.nameFieldNum, name)
		sportMessage.setValue(SportMesg.sportFieldNum, sport.rawValue)
		sportMessage.setValue(SportMesg.subSportFieldNum, subSport.rawValue)
		self.message = AGFitMessage(sportMessage)
	}

}
