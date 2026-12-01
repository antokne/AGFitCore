//
//  AGFitCoursePoint.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK

/// The typed message for a Course Point message (32).
public struct AGFitCoursePoint: AGFitTypedMessage {
	public let message: AGFitMessage

	/// The typed message for `message`, or nil when it is not a Course Point message.
	public init?(_ message: AGFitMessage) {
		guard message.kind == .coursePoint else { return nil }
		self.message = message
	}

	/// Makes a new Course Point message.
	public init(name: String? = nil, distance: Measurement<UnitLength>? = nil, pointType: AGFitCoursePointType? = nil) {
		let coursePoint = AGFitGarminMessage.new(.coursePoint)
		coursePoint.setValue(CoursePointMesg.nameFieldNum, name)
		coursePoint.setValue(CoursePointMesg.distanceFieldNum, distance?.converted(to: .meters).value)
		coursePoint.setValue(CoursePointMesg.typeFieldNum, pointType?.rawValue)
		self.message = AGFitMessage(coursePoint)
	}


	/// The name of the course point, for example "Turn right at bakery".
	public var name: String? {
		garmin.string(CoursePointMesg.nameFieldNum)
	}

	/// The distance from the start of the course.
	public var distance: Measurement<UnitLength>? {
		garmin.measurement(CoursePointMesg.distanceFieldNum)
	}

	/// The type of the course point, for example `.summit`.
	public var pointType: AGFitCoursePointType? {
		garmin.integer(CoursePointMesg.typeFieldNum, as: UInt8.self).flatMap(AGFitCoursePointType.init(rawValue:))
	}
}
