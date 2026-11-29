//
//  AGFitGoldenCards.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
@testable import AGFitCore

/// The values that the summary cards show, from the AGFitCore view models.
///
/// Each card is a dictionary from the view model property name to its text. A nil value is `null`.
enum AGFitGoldenCards {

	typealias Values = [String: String?]

	static func session(_ session: AGFitSessionViewModel, index: Int) -> Values {
		[
			"session": String(index),
			"isValid": String(session.isValid),
			"productNameFormatted": session.productNameFormatted,
			"elemntBatteryUsageFormatted": session.elemntBatteryUsageFormatted,
			"startDateFormatted": session.startDateFormatted,
			"startTimeFormatted": session.startTimeFormatted,
			"sportName": session.sportName,
			"durationFormatted": session.durationFormatted,
			"distanceFormatted": session.distanceFormatted,
			"avgSpeedFormatted": session.avgSpeedFormatted,
			"maxSpeedFormatted": session.maxSpeedFormatted,
			"avgCadenceFormatted": session.avgCadenceFormatted,
			"maxCadenceFormatted": session.maxCadenceFormatted,
			"avgPowerFormatted": session.avgPowerFormatted,
			"maxPowerFormatted": session.maxPowerFormatted,
			"avgHeartrateFormatted": session.avgHeartrateFormatted,
			"maxHeartrateFormatted": session.maxHeartrateFormatted,
			"caloriesFormatted": session.caloriesFormatted,
			"thresholdPowerFormatted": session.thresholdPowerFormatted,
			"thresholdPower": session.thresholdPower.map { String($0) },
			"tssFormatted": session.tssFormatted,
			"ifFormatted": session.ifFormatted,
			"npFormatted": session.npFormatted,
			"kjFormatted": session.kjFormatted,
			"viFormatted": session.viFormatted,
			"ascentFormatted": session.ascentFormatted
		]
	}

	static func lap(_ lap: AGFitLapViewModel, session: Int, index: Int) -> Values {
		[
			"session": String(session),
			"lap": String(index),
			"startTimeFormatted": lap.startTimeFormatted,
			"totalTimeFormatted": lap.totalTimeFormatted,
			"distanceFormatted": lap.distanceFormatted,
			"avgSpeedFormatted": lap.avgSpeedFormatted,
			"maxSpeedFormatted": lap.maxSpeedFormatted,
			"avgCadenceFormatted": lap.avgCadenceFormatted,
			"maxCadenceFormatted": lap.maxCadenceFormatted,
			"avgPowerFormatted": lap.avgPowerFormatted,
			"maxPowerFormatted": lap.maxPowerFormatted,
			"avgHeartrateFormatted": lap.avgHeartrateFormatted,
			"maxHeartrateFormatted": lap.maxHeartrateFormatted
		]
	}

	static func device(_ device: AGFitDeviceViewModel, key: UInt8) -> Values {
		[
			"key": String(key),
			"manufacturer": device.manufacturer,
			"productName": device.productName,
			"batteryState": device.batteryState,
			"deviceIndex": device.deviceIndex.map { String($0) },
			"batteryUsage": device.batteryUsage,
			"batteryEstimate": device.batteryEstimate
		]
	}

	/// `id` is not in the card, because it is a random UUID when the segment has no UUID.
	static func segment(_ segment: AGFitSegmentViewModel) -> Values {
		[
			"startTimeFormatted": segment.startTimeFormatted,
			"durationFormatted": segment.durationFormatted,
			"name": segment.name,
			"typeName": segment.typeName,
			"url": segment.url?.absoluteString
		]
	}

	static func course(_ course: AGFitCourseViewModel) -> Values {
		[
			"estimatedDuration": course.estimatedDuration,
			"ascentFormatted": course.ascentFormatted,
			"coursePointCount": String(course.coursePoints.count)
		]
	}

	static func coursePoint(_ point: CoursePointMessage) -> Values {
		let point = WFFitCoursePoint(coursePoint: point)
		return [
			"title": point.title,
			"latitude": point.coordinate.latitude.formatted(.number.precision(.fractionLength(5))),
			"longitude": point.coordinate.longitude.formatted(.number.precision(.fractionLength(5)))
		]
	}

	static func activity(_ activity: AGFitActivityViewModel) -> Values {
		[
			"secondsFromGMT": String(activity.secondsFromGMT),
			"localTimeZone": activity.localTimeZone?.identifier
		]
	}
}
