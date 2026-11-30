//
//  AGFitCoursePoint.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK

/// The typed message for a Course Point message (32).
public struct AGFitCoursePoint: AGFitTypedMessage {
	public let message: AGFitMessage
	/// The fork message, or nil when the Garmin backend decoded the message.
	let coursePoint: CoursePointMessage?

	/// The typed message for `message`, or nil when it is not a Course Point message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .coursePoint else { return nil }
		self.message = message
		self.coursePoint = message.fitMessage as? CoursePointMessage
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
		coursePoint?.name ?? garmin?.string(CoursePointMesg.nameFieldNum)
	}

	/// The distance from the start of the course.
	public var distance: Measurement<UnitLength>? {
		coursePoint?.distance ?? garmin?.measurement(CoursePointMesg.distanceFieldNum)
	}

	/// The type of the course point, for example `.summit`.
	public var pointType: AGFitCoursePointType? {
		coursePoint?.pointType.map(AGFitCoursePointType.init) ?? garmin?.integer(CoursePointMesg.typeFieldNum, as: UInt8.self).flatMap(AGFitCoursePointType.init(rawValue:))
	}
}
