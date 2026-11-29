//
//  AGFitGoldenSample.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
@testable import AGFitCore

/// One chart sample from `AGFitSamplesViewModel`.
struct AGFitGoldenSample: Codable, Equatable {
	var index: Int
	var time: Int
	var paused: Bool
	var distance: Int
	var distanceText: String
	var speedText: String
	var speed: Double?
	var cadence: Double?
	var heartRate: Double?
	var power: Double?
	var latitude: Double?
	var longitude: Double?
	var gpsAccuracy: Double?
	var altitude: Double?

	/// Short keys keep each line of the snapshot file short.
	enum CodingKeys: String, CodingKey {
		case index = "i"
		case time = "t"
		case paused
		case distance = "dist"
		case distanceText = "distText"
		case speedText
		case speed
		case cadence = "cad"
		case heartRate = "hr"
		case power = "pwr"
		case latitude = "lat"
		case longitude = "lng"
		case gpsAccuracy = "gpsAcc"
		case altitude = "alt"
	}

	init(_ sample: AGFitSampleViewModel) {
		index = sample.index
		time = sample.time
		paused = sample.paused
		distance = sample.distanceM
		distanceText = sample.distanceFormatted
		speedText = sample.speedFormatted
		speed = sample.speed?.doubleValue
		cadence = sample.cadence?.doubleValue
		heartRate = sample.heartrate?.doubleValue
		power = sample.power?.doubleValue
		latitude = sample.lat?.doubleValue
		longitude = sample.lng?.doubleValue
		gpsAccuracy = sample.gpsAccuracy?.doubleValue
		altitude = sample.altitude?.doubleValue
	}
}
