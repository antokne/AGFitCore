//
//  AGFitCourse.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK

/// The typed message for a Course message (31).
public struct AGFitCourse: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not a Course message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .course else { return nil }
		self.message = message
	}

	/// Makes a new Course message.
	public init(name: String? = nil, sport: AGFitSport? = nil) {
		let course = AGFitGarminMessage.new(.course)
		course.setValue(CourseMesg.nameFieldNum, name)
		course.setValue(CourseMesg.sportFieldNum, sport?.rawValue)
		self.message = AGFitMessage(course)
	}


	/// The name of the course.
	public var name: String? {
		garmin.string(CourseMesg.nameFieldNum)
	}
}
