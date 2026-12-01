//
//  AGFitCoursePoint+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitCoursePoint {

	var timestamp: Date? {
		garmin.date(CoursePointMesg.timestampFieldNum)
	}

	var latitude: Measurement<UnitAngle>? {
		garmin.measurement(CoursePointMesg.positionLatFieldNum)
	}

	var longitude: Measurement<UnitAngle>? {
		garmin.measurement(CoursePointMesg.positionLongFieldNum)
	}

	var messageIndex: UInt16? {
		garmin.integer(CoursePointMesg.messageIndexFieldNum, as: UInt16.self)
	}
}
