//
//  MeasurementDisplayType+DisplayName.swift
//  FitViewer
//
//  Created by Antony Gardiner on 7/02/23.
//  Copyright © 2023 WahooFitness. All rights reserved.
//

import Foundation
import FitDataProtocol

/// Display names of the fork values. The typed messages use them for the message text.
extension MeasurementDisplayType {
	public var stringValue: String {
		switch self {
		case .metric:
			return "metric"
		case .statute:
			return "statute"
		case .nautical:
			return "nautical"
		case .invalid:
			return "invalid"
		}
	}
}
