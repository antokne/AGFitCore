//
//  AGFitCourse.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK

/// The typed message for a Course message (31).
public struct AGFitCourse: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let course: CourseMessage?

	/// The typed message for `message`, or nil when it is not a Course message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .course else { return nil }
		self.message = message
		self.course = message.fitMessage as? CourseMessage
	}

	/// Makes a new Course message.
	public init(name: String? = nil, sport: AGFitSport? = nil) {
		let course = CourseMessage(name: name, sport: sport?.sport)
		self.message = AGFitMessage(course)
		self.course = course
	}

	init(_ course: CourseMessage) {
		self.message = AGFitMessage(course)
		self.course = course
	}

	/// The name of the course.
	public var name: String? {
		course?.name ?? garmin?.string(CourseMesg.nameFieldNum)
	}
}
