//
//  AGFitSportMessage.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

/// The typed message for a Sport message (12).
public struct AGFitSportMessage {
	public let message: AGFitMessage
	let sportMessage: SportMessage

	/// The typed message for `message`, or nil when it is not a Sport message.
	public init?(_ message: AGFitMessage) {
		guard let sportMessage = message.fitMessage as? SportMessage else { return nil }
		self.message = message
		self.sportMessage = sportMessage
	}
}

// MARK: - Fields for the message text

extension AGFitSportMessage {

	var name: String? {
		sportMessage.name
	}

	var sport: AGFitEnumValue? {
		sportMessage.sport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}

	var subSport: AGFitEnumValue? {
		sportMessage.subSport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}
}

// MARK: - New recordings

extension AGFitSportMessage {

	/// Makes a Sport message.
	init(name: String?, sport: AGFitSport, subSport: AGFitSubSport) {
		let sportMessage = SportMessage(name: name, sport: sport.sport, subSport: subSport.subSport)
		self.message = AGFitMessage(sportMessage)
		self.sportMessage = sportMessage
	}
}
