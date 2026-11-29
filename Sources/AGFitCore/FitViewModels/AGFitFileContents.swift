//
//  AGFitFileContents.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import AGCore
import FitDataProtocol

/// The view models of one FIT file: chart samples, sessions with laps, devices, course, segments and activity.
///
/// `read(from:sampleRate:filter:)` reads the file and gives each message to the view models in file order.
/// FitViewer and the golden tests use this type, so they make the view models in the same steps.
public final class AGFitFileContents {

	let logger = AGLogger(subsystem: "com.antokne.fitcore", category: "AGFitFileContents")

	/// Gets all messages of the file, if not nil.
	public let rawFitViewModel: AGRawFitViewModel?
	public let config: AGFitConfigViewModel

	public private(set) var samples = AGFitSamplesViewModel()
	/// The sessions of the file. Each session has the laps before it.
	public private(set) var sessions: [AGFitSessionViewModel] = []
	public private(set) var course: AGFitCourseViewModel?
	public private(set) var segments: [AGFitSegmentViewModel] = []
	public private(set) var activity: AGFitActivityViewModel?
	/// Heart rate and power values of the Records that are not paused, with the zones of the file.
	public let zonesCalculator = AGZonesCalculator()
	/// The Records that are not paused, and the events.
	public let accumulator = AGFitAccumulator()

	private var currentLaps: [AGFitLapViewModel] = []
	private var recordIndex = 0
	private var sampleRate = 0

	public init(rawFitViewModel: AGRawFitViewModel? = nil, config: AGFitConfigViewModel = AGFitConfigViewModel()) {
		self.rawFitViewModel = rawFitViewModel
		self.config = config
	}

	/// Reads the file. It keeps unknown messages, so a save can write them again.
	///
	/// - Parameters:
	///   - url: The FIT file.
	///   - sampleRate: Makes a chart sample from each `sampleRate`-th Record. 0 or 1 uses all Records.
	///   - filter: The messages to read.
	public func read(from url: URL, sampleRate: Int = 0, filter: AGFitReadFilter = .all) {
		self.sampleRate = sampleRate
		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true)
		reader.read(filter: filter)
		add(reader.messages)
		rawFitViewModel?.keepFieldDescriptions(of: reader)
	}

	/// Gives the messages to the view models, in order.
	public func add(_ messages: [AGFitMessage]) {
		for message in messages {
			add(message)
		}
	}

	private func add(_ message: AGFitMessage) {
		rawFitViewModel?.handleFitMessage(message: message)

		switch message.fitMessage {
		case let record as RecordMessage:
			add(record: record)
		case let event as EventMessage:
			accumulator.event(event: event)
		case is HeartRateZoneMessage, is PowerZoneMessage:
			addZone(message.fitMessage)
		default:
			addSummary(message.fitMessage)
		}
	}

	/// Gives a Session, Lap, Course, Course Point, Device Info, Segment Lap or Activity message to its view model.
	private func addSummary(_ message: FitMessage) {
		switch message {
		case let session as SessionMessage:
			let model = AGFitSessionViewModel(with: session)
			model.laps = currentLaps
			currentLaps = []
			sessions.append(model)
		case let lap as LapMessage:
			currentLaps.append(AGFitLapViewModel(lapMessage: lap))
			course?.lap = AGFitLap(lap)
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

	/// Adds the upper limit of a heart rate zone or a power zone.
	private func addZone(_ message: FitMessage) {
		if let zone = message as? HeartRateZoneMessage, let value = zone.heartRate?.value {
			zonesCalculator.addZone(index: Int(zone.messageIndex?.index ?? 0), type: .heartrate, hiLimit: UInt16(value))
		}
		if let zone = message as? PowerZoneMessage, let value = zone.highLevel?.value {
			zonesCalculator.addZone(index: Int(zone.messageIndex?.index ?? 0), type: .power, hiLimit: UInt16(value))
		}
	}

	private func add(record: RecordMessage) {
		defer { recordIndex += 1 }
		guard sampleRate == 0 || recordIndex % sampleRate == 0 else { return }

		let sample = AGFitSampleViewModel(withIndex: recordIndex, record: record)
		samples.add(sample: sample)
		guard sample.paused == false else { return }

		if let heartRate = sample.heartrate?.intValue {
			zonesCalculator.add(type: .heartrate, instantValue: heartRate, timeDeltaS: 1)
		}
		if let power = sample.power?.intValue {
			zonesCalculator.add(type: .power, instantValue: power, timeDeltaS: 1)
		}
		accumulator.accumulateRecord(record: record)
	}
}
