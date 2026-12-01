//
//  AGFitMaximumRule.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 2/12/26.
//

import Foundation

/// How the rebuilder sets the maximum fields (max speed, heart rate, cadence and power) of a Lap and a Session.
public enum AGFitMaximumRule: Sendable {
	/// Keep the original value when it is higher than the recalculated value.
	/// Use this rule when the change only adds records (a Paused Record conversion).
	case keepHigherOriginal
	/// Always use the recalculated value. Use this rule when the change removes records (a trim).
	case recalculate
}
