//
//  AGFitCourse+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitCourse {

	var capabilities: AGFitEnumValue? {
		garmin.enumValue(CourseMesg.capabilitiesFieldNum)
	}

	var sport: AGFitEnumValue? {
		garmin.enumValue(CourseMesg.sportFieldNum, name: AGFitGarminNames.sport)
	}

	var subSport: AGFitEnumValue? {
		garmin.enumValue(CourseMesg.subSportFieldNum, name: AGFitGarminNames.subSport)
	}
}
