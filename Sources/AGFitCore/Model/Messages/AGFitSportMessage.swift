//
//  AGFitSportMessage.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

/// The typed message for a Sport message (12).
public struct AGFitSportMessage: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let sportMessage: SportMessage?

	/// The typed message for `message`, or nil when it is not a Sport message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .sport else { return nil }
		self.message = message
		self.sportMessage = message.fitMessage as? SportMessage
	}
}

// MARK: - Fields for the message text

extension AGFitSportMessage {

	var name: String? {
		sportMessage?.name ?? garmin?.string(SportMesg.nameFieldNum)
	}

	var sport: AGFitEnumValue? {
		sportMessage?.sport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(SportMesg.sportFieldNum, name: AGFitGarminNames.sport)
	}

	var subSport: AGFitEnumValue? {
		sportMessage?.subSport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(SportMesg.subSportFieldNum, name: AGFitGarminNames.subSport)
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
