//
//  CoursePoint+DisplayName.swift
//  FitViewer
//
//  Created by Antony Gardiner on 8/02/23.
//  Copyright © 2023 WahooFitness. All rights reserved.
//

import Foundation
import FitDataProtocol

/// Display names of the fork values. The typed messages use them for the message text.
extension CoursePoint {
	public var stringValue: String {
		switch self {
		case .generic:
			return "generic"
		case .summit:
			return "summit"
		case .valley:
			return "valley"
		case .water:
			return "water"
		case .food:
			return "food"
		case .danger:
			return "danger"
		case .left:
			return "left"
		case .right:
			return "right"
		case .straight:
			return "straight"
		case .firstAid:
			return "firstAid"
		case .fourthCategory:
			return "fourthCategory"
		case .thirdCategory:
			return "thirdCategory"
		case .secondCategory:
			return "secondCategory"
		case .firstCategory:
			return "firstCategory"
		case .horsCategory:
			return "horsCategory"
		case .sprint:
			return "sprint"
		case .leftFork:
			return "leftFork"
		case .rightFork:
			return "rightFork"
		case .middleFork:
			return "middleFork"
		case .slightLeft:
			return "slightLeft"
		case .sharpLeft:
			return "sharpLeft"
		case .slightRight:
			return "slightRight"
		case .sharpRight:
			return "sharpRight"
		case .uTurn:
			return "uTurn"
		case .segmentStart:
			return "segmentStart"
		case .segmentEnd:
			return "segmentEnd"
		case .invalid:
			return "invalid"
		}
	}
}
