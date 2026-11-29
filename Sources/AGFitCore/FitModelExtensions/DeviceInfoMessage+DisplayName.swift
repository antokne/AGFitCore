//
//  DeviceInfoMessage+DisplayName.swift
//  FitViewer
//
//  Created by Antony Gardiner on 3/02/23.
//  Copyright © 2023 WahooFitness. All rights reserved.
//

import Foundation
import FitDataProtocol
import AntMessageProtocol

extension DeviceInfoMessage {
	public var batteryPercent: Int? {
		for devValue in developerValues {
			if let name = devValue.fieldName, let value = devValue.value as? Double {
				if name == "charge" {
					return Int(value)
				}
			}
		}
		return nil
	}

}

/// Display names of the fork values. The typed messages use them for the message text.
extension DeviceType {
	var stringValue: String {
		switch self {

		case .unknown:
			return "Unknown"
		case .sync:
			return "Sync"
		case .bikePower:
			return "Power"
		case .multiSportSpeedDistance:
			return "multisportSpeed/Dist"
		case .controls:
			return "Control"
		case .fitnessEquipment:
			return "FE"
		case .bloodPressure:
			return "BP"
		case .geoCache:
			return "GeoCache"
		case .lightElectricVehicle:
			return "LEV"
		case .activityMonitor:
			return "Monitor"
		case .environment:
			return "Env"
		case .racquet:
			return "Racquet"
		case .muscleOxygen:
			return "MO2"
		case .bikeShifting:
			return "Gears"
		case .bikeLights:
			return "Light"
		case .bikeLightsSecondary:
			return "Light"
		case .bikeRadar:
			return "Radar"
		case .tracker:
			return "Tracker"
		case .dropperSeatpost:
			return "Dropper Post"
		case .bikeSuspension:
			return "Suspension"
		case .weightScale:
			return "Scale"
		case .heartRate:
			return "HR"
		case .bikeSpeedCadence:
			return "Speed/Cadence"
		case .bikeCadence:
			return "Cadence"
		case .bikeSpeed:
			return "Speed"
		case .strideBasedSpeedDistance:
			return "Stride"
		}
	}
}
