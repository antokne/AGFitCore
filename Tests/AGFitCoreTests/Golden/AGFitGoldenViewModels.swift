//
//  AGFitGoldenViewModels.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol
@testable import AGFitCore

/// The AGFitCore view models of one file, made in the same steps as `AGFitFile.read` in FitViewer.
///
/// The view models get the messages in file order. Keep these steps the same as the app.
struct AGFitGoldenViewModels {
	let samples = AGFitSamplesViewModel()
	let config = AGFitConfigViewModel()
	private(set) var sessions: [AGFitSessionViewModel] = []
	private(set) var course: AGFitCourseViewModel?
	private(set) var segments: [AGFitSegmentViewModel] = []
	private(set) var activity: AGFitActivityViewModel?

	private var currentLaps: [AGFitLapViewModel] = []
	private var recordIndex = 0

	init(messages: [FitMessage]) {
		for message in messages {
			add(message)
		}
	}

	private mutating func add(_ message: FitMessage) {
		switch message {
		case let record as RecordMessage:
			samples.add(sample: AGFitSampleViewModel(withIndex: recordIndex, record: record))
			recordIndex += 1
		case let session as SessionMessage:
			let model = AGFitSessionViewModel(with: session)
			model.laps = currentLaps
			currentLaps = []
			sessions.append(model)
		case let lap as LapMessage:
			currentLaps.append(AGFitLapViewModel(lapMessage: lap))
			course?.lap = lap
		case let newCourse as CourseMessage:
			course = AGFitCourseViewModel(course: newCourse)
		case let coursePoint as CoursePointMessage:
			course?.addCoursePoint(coursePoint: coursePoint)
		case let device as DeviceInfoMessage:
			config.addDeviceInfoMessage(deviceInfoMessage: device)
		case let segment as SegmentLapMessage:
			segments.append(AGFitSegmentViewModel(segment: segment))
		case let newActivity as ActivityMessage:
			activity = AGFitActivityViewModel(with: newActivity)
		default:
			break
		}
	}
}
