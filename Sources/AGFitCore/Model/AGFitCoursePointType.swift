//
//  AGFitCoursePointType.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol

/// The FIT `course_point` type of a Course Point message.
public enum AGFitCoursePointType: UInt8, CaseIterable, Sendable {
	case generic = 0
	case summit = 1
	case valley = 2
	case water = 3
	case food = 4
	case danger = 5
	case left = 6
	case right = 7
	case straight = 8
	case firstAid = 9
	case fourthCategory = 10
	case thirdCategory = 11
	case secondCategory = 12
	case firstCategory = 13
	case horsCategory = 14
	case sprint = 15
	case leftFork = 16
	case rightFork = 17
	case middleFork = 18
	case slightLeft = 19
	case sharpLeft = 20
	case slightRight = 21
	case sharpRight = 22
	case uTurn = 23
	case segmentStart = 24
	case segmentEnd = 25
	case invalid = 255

	/// The display name, for example "summit".
	public var name: String {
		coursePoint.stringValue
	}

	/// The fork value. The two enums have the same raw values.
	var coursePoint: CoursePoint {
		CoursePoint(rawValue: rawValue) ?? .invalid
	}

	init(_ coursePoint: CoursePoint) {
		self = AGFitCoursePointType(rawValue: coursePoint.rawValue) ?? .invalid
	}
}
