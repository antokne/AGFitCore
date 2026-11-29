//
//  AGFitCoursePoint+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitCoursePoint {

	var timestamp: Date? {
		coursePoint.timeStamp?.recordDate
	}

	var latitude: Measurement<UnitAngle>? {
		coursePoint.position?.latitude
	}

	var longitude: Measurement<UnitAngle>? {
		coursePoint.position?.longitude
	}

	var messageIndex: UInt16? {
		coursePoint.messageIndex?.index
	}
}
