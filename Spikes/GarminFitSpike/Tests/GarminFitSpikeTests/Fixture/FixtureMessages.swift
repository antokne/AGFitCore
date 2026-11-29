//
//  FixtureMessages.swift
//  GarminFitSpikeTests
//

import Foundation

// The fixture types hold stored (raw) FIT values: the values before scale and offset.
// The fixture does not use the types of FitDataProtocol or of the Garmin SDK.
// Each type can make its expected canonical message. The field numbers come from the FIT profile.

/// FIT base type IDs (field description field 2).
enum FixtureBaseType: UInt8 {
	case uint8 = 0x02
	case sint16 = 0x83
	case uint16 = 0x84
	case string = 0x07
	case float32 = 0x88

	var elementType: CanonicalElementType {
		switch self {
		case .uint8: .unsigned(size: 1)
		case .sint16: .signed(size: 2)
		case .uint16: .unsigned(size: 2)
		case .string: .string
		case .float32: .float(size: 4)
		}
	}
}

struct FixtureFileId {
	var type: UInt8 = 4 // activity
	var manufacturer: UInt16 = 255 // development
	var product: UInt16 = 1
	var serialNumber: UInt32 = 3_456_789_012
	var timeCreated: UInt32
	var productName: String = "Spike"

	var canonical: CanonicalMessage {
		var message = CanonicalMessage(messageNumber: 0)
		message.set(0, type)
		message.set(1, manufacturer)
		message.set(2, product)
		message.set(3, serialNumber)
		message.set(4, timeCreated)
		message.set(8, string: productName)
		return message
	}
}

struct FixtureDeveloperDataId {
	var dataIndex: UInt8
	var applicationId: [UInt8]
	var applicationVersion: UInt32

	var canonical: CanonicalMessage {
		var message = CanonicalMessage(messageNumber: 207)
		message.set(1, bytes: applicationId, elementType: .bytes)
		message.set(3, dataIndex)
		message.set(4, applicationVersion)
		return message
	}
}

struct FixtureFieldDescription {
	var dataIndex: UInt8
	var fieldNumber: UInt8
	var baseType: FixtureBaseType
	var name: String
	var units: String?
	var nativeMessageNumber: UInt16

	var key: CanonicalDeveloperKey { CanonicalDeveloperKey(dataIndex: dataIndex, fieldNumber: fieldNumber) }

	var canonical: CanonicalMessage {
		var message = CanonicalMessage(messageNumber: 206)
		message.set(0, dataIndex)
		message.set(1, fieldNumber)
		message.set(2, baseType.rawValue)
		message.set(3, string: name)
		message.set(8, string: units)
		message.set(14, nativeMessageNumber)
		return message
	}
}

struct FixtureDeviceInfo {
	var timestamp: UInt32
	var deviceIndex: UInt8
	var manufacturer: UInt16
	var serialNumber: UInt32
	var product: UInt16
	/// Scale 100.
	var softwareVersion: UInt16
	var productName: String?

	var canonical: CanonicalMessage {
		var message = CanonicalMessage(messageNumber: 23)
		message.set(253, timestamp)
		message.set(0, deviceIndex)
		message.set(2, manufacturer)
		message.set(3, serialNumber)
		message.set(4, product)
		message.set(5, softwareVersion)
		message.set(27, string: productName)
		return message
	}
}

struct FixtureEvent {
	static let timer: UInt8 = 0
	static let start: UInt8 = 0
	static let stopAll: UInt8 = 4

	var timestamp: UInt32
	var event: UInt8 = FixtureEvent.timer
	var eventType: UInt8
	var eventGroup: UInt8 = 0

	var canonical: CanonicalMessage {
		var message = CanonicalMessage(messageNumber: 21)
		message.set(253, timestamp)
		message.set(0, event)
		message.set(1, eventType)
		message.set(4, eventGroup)
		return message
	}
}

/// The developer values of one Record or Paused Record.
struct FixtureRecordDeveloperValues {
	var radarRanges: [Int16]?
	var radarSpeeds: [UInt8]?
	var radarCount: UInt16?
	var wattsPerKilogram: Float?
	var motorSpeed: UInt16?
}

/// A Record (20) or a Paused Record (65280). Both use the Record field layout.
struct FixtureRecord {
	var isPaused = false
	var timestamp: UInt32
	var positionLat: Int32?
	var positionLong: Int32?
	/// Scale 5, offset 500.
	var altitude: UInt16?
	var heartRate: UInt8?
	var cadence: UInt8?
	/// Scale 100.
	var distance: UInt32?
	/// Scale 1000.
	var speed: UInt16?
	var power: UInt16?
	/// Scale 100.
	var grade: Int16?
	var temperature: Int8?
	var leftRightBalance: UInt8?
	var gpsAccuracy: UInt8?
	/// Scale 1000.
	var verticalSpeed: Int16?
	/// Scale 2.
	var leftTorqueEffectiveness: UInt8?
	var rightTorqueEffectiveness: UInt8?
	var leftPedalSmoothness: UInt8?
	var rightPedalSmoothness: UInt8?
	var developer = FixtureRecordDeveloperValues()

	var messageNumber: UInt16 { isPaused ? 65280 : 20 }

	func canonical(descriptions: [CanonicalDeveloperKey: FixtureFieldDescription]) -> CanonicalMessage {
		var message = CanonicalMessage(messageNumber: messageNumber)
		message.set(253, timestamp)
		message.set(0, positionLat)
		message.set(1, positionLong)
		message.set(2, altitude)
		message.set(3, heartRate)
		message.set(4, cadence)
		message.set(5, distance)
		message.set(6, speed)
		message.set(7, power)
		message.set(9, grade)
		message.set(13, temperature)
		message.set(30, leftRightBalance)
		message.set(31, gpsAccuracy)
		message.set(32, verticalSpeed)
		message.set(43, leftTorqueEffectiveness)
		message.set(44, rightTorqueEffectiveness)
		message.set(45, leftPedalSmoothness)
		message.set(46, rightPedalSmoothness)

		let keys = FixtureDeveloperKeys.self
		if let value = developer.radarRanges {
			message.setDeveloper(keys.radarRanges, bytes: value.flatMap { CanonicalBytes.littleEndian($0) }, elementType: .signed(size: 2))
		}
		if let value = developer.radarSpeeds {
			message.setDeveloper(keys.radarSpeeds, bytes: value, elementType: .unsigned(size: 1))
		}
		if let value = developer.radarCount {
			message.setDeveloper(keys.radarCount, bytes: CanonicalBytes.littleEndian(value), elementType: .unsigned(size: 2))
		}
		if let value = developer.wattsPerKilogram {
			message.setDeveloper(keys.wattsPerKilogram, bytes: CanonicalBytes.littleEndian(value), elementType: .float(size: 4))
		}
		if let value = developer.motorSpeed {
			message.setDeveloper(keys.motorSpeed, bytes: CanonicalBytes.littleEndian(value), elementType: .unsigned(size: 2))
		}
		return message
	}
}

/// The summary values that a Lap and a Session both have.
struct FixtureSummary {
	var timestamp: UInt32
	var startTime: UInt32
	var startPositionLat: Int32?
	var startPositionLong: Int32?
	/// Scale 1000.
	var totalElapsedTime: UInt32
	/// Scale 1000.
	var totalTimerTime: UInt32
	/// Scale 100.
	var totalDistance: UInt32
	var totalCalories: UInt16
	/// Scale 1000.
	var averageSpeed: UInt16
	/// Scale 1000.
	var maximumSpeed: UInt16
	var averageHeartRate: UInt8
	var maximumHeartRate: UInt8
	var averageCadence: UInt8
	var maximumCadence: UInt8
	var averagePower: UInt16
	var maximumPower: UInt16
	var totalAscent: UInt16
	var totalDescent: UInt16
}

struct FixtureLap {
	var messageIndex: UInt16
	var summary: FixtureSummary
	var endPositionLat: Int32?
	var endPositionLong: Int32?
	var lapTrigger: UInt8 = 0 // manual
	var sport: UInt8 = 2 // cycling

	var canonical: CanonicalMessage {
		var message = CanonicalMessage(messageNumber: 19)
		message.set(254, messageIndex)
		message.set(253, summary.timestamp)
		message.set(0, UInt8(9)) // event lap
		message.set(1, UInt8(1)) // stop
		message.set(2, summary.startTime)
		message.set(3, summary.startPositionLat)
		message.set(4, summary.startPositionLong)
		message.set(5, endPositionLat)
		message.set(6, endPositionLong)
		message.set(7, summary.totalElapsedTime)
		message.set(8, summary.totalTimerTime)
		message.set(9, summary.totalDistance)
		message.set(11, summary.totalCalories)
		message.set(13, summary.averageSpeed)
		message.set(14, summary.maximumSpeed)
		message.set(15, summary.averageHeartRate)
		message.set(16, summary.maximumHeartRate)
		message.set(17, summary.averageCadence)
		message.set(18, summary.maximumCadence)
		message.set(19, summary.averagePower)
		message.set(20, summary.maximumPower)
		message.set(21, summary.totalAscent)
		message.set(22, summary.totalDescent)
		message.set(24, lapTrigger)
		message.set(25, sport)
		return message
	}
}

struct FixtureSession {
	var summary: FixtureSummary
	var sport: UInt8 = 2 // cycling
	var subSport: UInt8 = 7 // road
	var firstLapIndex: UInt16 = 0
	var numberOfLaps: UInt16
	var thresholdPower: UInt16 = 250
	/// Scale 10.
	var trainingStressScore: UInt16 = 1234
	/// Scale 1000.
	var intensityFactor: UInt16 = 850
	var bikeName: String? = "Spike Bike"

	var canonical: CanonicalMessage {
		var message = CanonicalMessage(messageNumber: 18)
		message.set(254, UInt16(0))
		message.set(253, summary.timestamp)
		message.set(0, UInt8(8)) // event session
		message.set(1, UInt8(1)) // stop
		message.set(2, summary.startTime)
		message.set(3, summary.startPositionLat)
		message.set(4, summary.startPositionLong)
		message.set(5, sport)
		message.set(6, subSport)
		message.set(7, summary.totalElapsedTime)
		message.set(8, summary.totalTimerTime)
		message.set(9, summary.totalDistance)
		message.set(11, summary.totalCalories)
		message.set(14, summary.averageSpeed)
		message.set(15, summary.maximumSpeed)
		message.set(16, summary.averageHeartRate)
		message.set(17, summary.maximumHeartRate)
		message.set(18, summary.averageCadence)
		message.set(19, summary.maximumCadence)
		message.set(20, summary.averagePower)
		message.set(21, summary.maximumPower)
		message.set(22, summary.totalAscent)
		message.set(23, summary.totalDescent)
		message.set(25, firstLapIndex)
		message.set(26, numberOfLaps)
		message.set(35, trainingStressScore)
		message.set(36, intensityFactor)
		message.set(45, thresholdPower)
		if let bikeName {
			message.setDeveloper(FixtureDeveloperKeys.bikeName, bytes: Array(bikeName.utf8), elementType: .string)
		}
		return message
	}
}

struct FixtureActivity {
	var timestamp: UInt32
	/// Scale 1000.
	var totalTimerTime: UInt32
	var numberOfSessions: UInt16 = 1
	var type: UInt8 = 0 // manual
	var localTimestamp: UInt32

	var canonical: CanonicalMessage {
		var message = CanonicalMessage(messageNumber: 34)
		message.set(253, timestamp)
		message.set(0, totalTimerTime)
		message.set(1, numberOfSessions)
		message.set(2, type)
		message.set(3, UInt8(26)) // event activity
		message.set(4, UInt8(1)) // stop
		message.set(5, localTimestamp)
		return message
	}
}

enum FixtureMessage {
	case fileId(FixtureFileId)
	case developerDataId(FixtureDeveloperDataId)
	case fieldDescription(FixtureFieldDescription)
	case deviceInfo(FixtureDeviceInfo)
	case event(FixtureEvent)
	case record(FixtureRecord)
	case lap(FixtureLap)
	case session(FixtureSession)
	case activity(FixtureActivity)
}

/// The developer fields of the fixture.
enum FixtureDeveloperKeys {
	static let radarRanges = CanonicalDeveloperKey(dataIndex: 0, fieldNumber: 0)
	static let radarSpeeds = CanonicalDeveloperKey(dataIndex: 0, fieldNumber: 1)
	static let radarCount = CanonicalDeveloperKey(dataIndex: 0, fieldNumber: 2)
	static let wattsPerKilogram = CanonicalDeveloperKey(dataIndex: 1, fieldNumber: 0)
	static let motorSpeed = CanonicalDeveloperKey(dataIndex: 1, fieldNumber: 1)
	static let bikeName = CanonicalDeveloperKey(dataIndex: 1, fieldNumber: 2)
}
