//
//  AGFitCoursePoint+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitCoursePoint {

	var timestamp: Date? {
		coursePoint?.timeStamp?.recordDate ?? garmin?.date(CoursePointMesg.timestampFieldNum)
	}

	var latitude: Measurement<UnitAngle>? {
		coursePoint?.position?.latitude ?? garmin?.measurement(CoursePointMesg.positionLatFieldNum)
	}

	var longitude: Measurement<UnitAngle>? {
		coursePoint?.position?.longitude ?? garmin?.measurement(CoursePointMesg.positionLongFieldNum)
	}

	var messageIndex: UInt16? {
		coursePoint?.messageIndex?.index ?? garmin?.integer(CoursePointMesg.messageIndexFieldNum, as: UInt16.self)
	}
}
