//
//  AGFitCourse+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FITSwiftSDK
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitCourse {

	var capabilities: AGFitEnumValue? {
		course?.capabilities.map { AGFitEnumValue(rawValue: Int($0.rawValue)) } ?? garmin?.enumValue(CourseMesg.capabilitiesFieldNum)
	}

	var sport: AGFitEnumValue? {
		course?.sport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(CourseMesg.sportFieldNum, name: AGFitGarminNames.sport)
	}

	var subSport: AGFitEnumValue? {
		course?.subSport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) } ?? garmin?.enumValue(CourseMesg.subSportFieldNum, name: AGFitGarminNames.subSport)
	}
}
