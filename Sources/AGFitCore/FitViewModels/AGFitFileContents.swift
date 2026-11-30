//
//  AGFitFileContents.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import AGCore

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
	///   - backend: The library that decodes the file. Defaults to `AGFitBackend.defaultBackend`.
	public func read(from url: URL, sampleRate: Int = 0, filter: AGFitReadFilter = .all, backend: AGFitBackend = AGFitBackend.defaultBackend) {
		self.sampleRate = sampleRate
		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true, backend: backend)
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

		switch message.kind {
		case .record, .pausedRecord:
			if let record = AGFitRecord(message) {
				add(record: record)
			}
		case .event:
			if let event = AGFitEvent(message) {
				accumulator.event(event: event)
			}
		case .heartRateZone:
			if let zone = AGFitHeartRateZone(message), let value = zone.heartRate?.value {
				zonesCalculator.addZone(index: Int(zone.messageIndex ?? 0), type: .heartrate, hiLimit: UInt16(value))
			}
		case .powerZone:
			if let zone = AGFitPowerZone(message), let value = zone.highLevel?.value {
				zonesCalculator.addZone(index: Int(zone.messageIndex ?? 0), type: .power, hiLimit: UInt16(value))
			}
		default:
			addSummary(message)
		}
	}

	/// Gives a Session, Lap, Course, Course Point, Device Info, Segment Lap or Activity message to its view model.
	private func addSummary(_ message: AGFitMessage) {
		switch message.kind {
		case .session:
			guard let session = AGFitSession(message) else { return }
			let model = AGFitSessionViewModel(with: session)
			model.laps = currentLaps
			currentLaps = []
			sessions.append(model)
		case .lap:
			guard let lap = AGFitLap(message) else { return }
			currentLaps.append(AGFitLapViewModel(lap: lap))
			course?.lap = lap
		case .course:
			course = AGFitCourseViewModel(course: AGFitCourse(message))
		case .coursePoint:
			if let coursePoint = AGFitCoursePoint(message) {
				course?.addCoursePoint(coursePoint)
			}
		case .deviceInfo:
			if let deviceInfo = AGFitDeviceInfo(message) {
				config.addDeviceInfo(deviceInfo)
			}
		case .segmentLap:
			if let segment = AGFitSegmentLap(message) {
				segments.append(AGFitSegmentViewModel(segment: segment))
			}
		case .activity:
			if let activity = AGFitActivity(message) {
				self.activity = AGFitActivityViewModel(with: activity)
			}
		default:
			break
		}
	}

	private func add(record: AGFitRecord) {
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
