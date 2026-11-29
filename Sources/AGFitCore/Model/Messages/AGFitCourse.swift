//
//  AGFitCourse.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol

/// The typed message for a Course message (31).
public struct AGFitCourse {
	public let message: AGFitMessage
	let course: CourseMessage

	/// The typed message for `message`, or nil when it is not a Course message.
	public init?(_ message: AGFitMessage) {
		guard let course = message.fitMessage as? CourseMessage else { return nil }
		self.message = message
		self.course = course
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
		course.name
	}
}
