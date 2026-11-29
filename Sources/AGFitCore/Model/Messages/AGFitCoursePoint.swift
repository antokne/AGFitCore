//
//  AGFitCoursePoint.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol

/// The typed message for a Course Point message (32).
public struct AGFitCoursePoint {
	public let message: AGFitMessage
	let coursePoint: CoursePointMessage

	/// The typed message for `message`, or nil when it is not a Course Point message.
	public init?(_ message: AGFitMessage) {
		guard let coursePoint = message.fitMessage as? CoursePointMessage else { return nil }
		self.message = message
		self.coursePoint = coursePoint
	}

	/// Makes a new Course Point message.
	public init(name: String? = nil, distance: Measurement<UnitLength>? = nil, pointType: AGFitCoursePointType? = nil) {
		let coursePoint = CoursePointMessage(name: name, distance: distance, pointType: pointType?.coursePoint)
		self.message = AGFitMessage(coursePoint)
		self.coursePoint = coursePoint
	}

	init(_ coursePoint: CoursePointMessage) {
		self.message = AGFitMessage(coursePoint)
		self.coursePoint = coursePoint
	}

	/// The name of the course point, for example "Turn right at bakery".
	public var name: String? {
		coursePoint.name
	}

	/// The distance from the start of the course.
	public var distance: Measurement<UnitLength>? {
		coursePoint.distance
	}

	/// The type of the course point, for example `.summit`.
	public var pointType: AGFitCoursePointType? {
		coursePoint.pointType.map(AGFitCoursePointType.init)
	}
}
