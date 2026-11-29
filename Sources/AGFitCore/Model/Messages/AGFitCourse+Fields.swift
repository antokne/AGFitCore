//
//  AGFitCourse+Fields.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
import FitnessUnits

// MARK: - Fields for the message text

extension AGFitCourse {

	var capabilities: AGFitEnumValue? {
		course.capabilities.map { AGFitEnumValue(rawValue: Int($0.rawValue)) }
	}

	var sport: AGFitEnumValue? {
		course.sport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}

	var subSport: AGFitEnumValue? {
		course.subSport.map { AGFitEnumValue(rawValue: Int($0.rawValue), name: $0.stringValue) }
	}
}
