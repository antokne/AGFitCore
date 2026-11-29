//
//  ForkFixtureEncoder.swift
//  GarminFitSpikeTests
//

import Foundation
import FitDataProtocol
import FitnessUnits
import AntMessageProtocol

/// Encodes the fixture with the FitDataProtocol fork. It uses the typed initializers, as AGFitCore does.
enum ForkFixtureEncoder {

	/// The FIT epoch (1989-12-31 00:00 UTC) as a Unix time.
	static let fitEpoch: TimeInterval = 631_065_600

	/// The developer values that the fork could not encode. `addDeveloperData` returns false for them.
	struct Report {
		var failedDeveloperValues: [String] = []
	}

	static func encode(_ fixture: SpikeActivityFixture) throws -> (data: Data, report: Report) {
		var report = Report()
		var fileId: FileIdMessage?
		var developerDataIds: [DeveloperDataIdMessage] = []
		var descriptions: [CanonicalDeveloperKey: FieldDescriptionMessage] = [:]
		var messages: [FitMessage] = []

		for message in fixture.messages {
			switch message {
			case .fileId(let value):
				fileId = FileIdMessage(deviceSerialNumber: value.serialNumber,
									   fileCreationDate: time(value.timeCreated),
									   manufacturer: Manufacturer(id: value.manufacturer, name: "manufacturer"),
									   product: value.product,
									   fileType: FileType(rawValue: value.type),
									   productName: value.productName)

			case .developerDataId(let value):
				developerDataIds.append(DeveloperDataIdMessage(applicationId: Data(value.applicationId),
															   applicationVersion: value.applicationVersion,
															   dataIndex: value.dataIndex))

			case .fieldDescription(let value):
				let description = FieldDescriptionMessage(dataIndex: value.dataIndex,
														  definitionNumber: value.fieldNumber,
														  fieldName: value.name,
														  baseInfo: BaseTypeData(type: baseType(value.baseType)),
														  units: value.units,
														  baseUnits: nil,
														  messageNumber: value.nativeMessageNumber,
														  fieldNumber: nil)
				descriptions[value.key] = description

			case .deviceInfo(let value):
				messages.append(DeviceInfoMessage(timeStamp: time(value.timestamp),
												  serialNumber: value.serialNumber,
												  productName: value.productName,
												  manufacturer: Manufacturer(id: value.manufacturer, name: "manufacturer"),
												  product: value.product,
												  softwareVersion: value.softwareVersion,
												  deviceIndex: DeviceIndex(index: value.deviceIndex)))

			case .event(let value):
				messages.append(EventMessage(timeStamp: time(value.timestamp),
											 event: Event(rawValue: value.event),
											 eventType: EventType(rawValue: value.eventType),
											 eventGroup: value.eventGroup))

			case .record(let value):
				messages.append(makeRecord(value, descriptions: descriptions, report: &report))

			case .lap(let value):
				let summary = value.summary
				let lap = LapMessage(timeStamp: time(summary.timestamp),
									 messageIndex: MessageIndex(value: value.messageIndex),
									 event: .lap,
									 eventType: .stop,
									 startTime: time(summary.startTime),
									 startPosition: position(summary.startPositionLat, summary.startPositionLong),
									 endPosition: position(value.endPositionLat, value.endPositionLong),
									 totalElapsedTime: seconds(summary.totalElapsedTime),
									 totalTimerTime: seconds(summary.totalTimerTime),
									 totalDistance: Measurement(value: Double(summary.totalDistance) / 100, unit: UnitLength.meters),
									 totalCalories: Measurement(value: Double(summary.totalCalories), unit: UnitEnergy.kilocalories),
									 averageSpeed: Measurement(value: Double(summary.averageSpeed) / 1000, unit: UnitSpeed.metersPerSecond),
									 maximumSpeed: Measurement(value: Double(summary.maximumSpeed) / 1000, unit: UnitSpeed.metersPerSecond),
									 averageHeartRate: summary.averageHeartRate,
									 maximumHeartRate: summary.maximumHeartRate,
									 averageCadence: summary.averageCadence,
									 maximumCadence: summary.maximumCadence,
									 averagePower: Measurement(value: Double(summary.averagePower), unit: UnitPower.watts),
									 maximumPower: Measurement(value: Double(summary.maximumPower), unit: UnitPower.watts),
									 totalAscent: Measurement(value: Double(summary.totalAscent), unit: UnitLength.meters),
									 totalDescent: Measurement(value: Double(summary.totalDescent), unit: UnitLength.meters),
									 lapTrigger: LapTrigger(rawValue: value.lapTrigger),
									 sport: Sport(rawValue: value.sport))
				// The fork writes average and maximum speed in the enhanced fields. The fixture uses the standard fields.
				lap.moveSpeedToStandardFields()
				messages.append(lap)

			case .session(let value):
				let summary = value.summary
				let session = SessionMessage(timeStamp: time(summary.timestamp),
											 messageIndex: MessageIndex(value: 0),
											 event: .session,
											 eventType: .stop,
											 startTime: time(summary.startTime),
											 startPosition: position(summary.startPositionLat, summary.startPositionLong),
											 sport: Sport(rawValue: value.sport),
											 subSport: SubSport(rawValue: value.subSport),
											 totalElapsedTime: seconds(summary.totalElapsedTime),
											 totalTimerTime: seconds(summary.totalTimerTime),
											 totalDistance: Measurement(value: Double(summary.totalDistance) / 100, unit: UnitLength.meters),
											 totalCalories: Measurement(value: Double(summary.totalCalories), unit: UnitEnergy.kilocalories),
											 averageSpeed: Measurement(value: Double(summary.averageSpeed) / 1000, unit: UnitSpeed.metersPerSecond),
											 maximumSpeed: Measurement(value: Double(summary.maximumSpeed) / 1000, unit: UnitSpeed.metersPerSecond),
											 averageHeartRate: summary.averageHeartRate,
											 maximumHeartRate: summary.maximumHeartRate,
											 averageCadence: summary.averageCadence,
											 maximumCadence: summary.maximumCadence,
											 averagePower: Measurement(value: Double(summary.averagePower), unit: UnitPower.watts),
											 maximumPower: Measurement(value: Double(summary.maximumPower), unit: UnitPower.watts),
											 totalAscent: Measurement(value: Double(summary.totalAscent), unit: UnitLength.meters),
											 totalDescent: Measurement(value: Double(summary.totalDescent), unit: UnitLength.meters),
											 firstLapIndex: value.firstLapIndex,
											 numberOfLaps: value.numberOfLaps,
											 thresholdPower: Measurement(value: Double(value.thresholdPower), unit: UnitPower.watts))
				session.moveSpeedToStandardFields()
				session.setTrainingStressScore(Double(value.trainingStressScore) / 10)
				session.setIntensityFactor(Double(value.intensityFactor) / 1000)
				if let bikeName = value.bikeName, let description = descriptions[FixtureDeveloperKeys.bikeName] {
					if session.addDeveloperData(value: bikeName, fieldDescription: description) == false {
						report.failedDeveloperValues.append("session bike_name")
					}
				}
				messages.append(session)

			case .activity(let value):
				messages.append(ActivityMessage(timeStamp: time(value.timestamp),
												totalTimerTime: seconds(value.totalTimerTime),
												localTimeStamp: localTime(value.localTimestamp),
												numberOfSessions: value.numberOfSessions,
												activity: Activity(rawValue: value.type),
												event: .activity,
												eventType: .stop))
			}
		}

		guard let fileId else { throw EncodeError.noFileId }
		let encoder = FitFileEncoder(dataValidityStrategy: .none)
		let result = encoder.encode(fileIdMessage: fileId,
									messages: messages,
									developerDataIDs: developerDataIds,
									fieldDescriptions: fixture.messages.compactMap {
										if case .fieldDescription(let value) = $0 { descriptions[value.key] } else { nil }
									})
		switch result {
		case .success(let data): return (data, report)
		case .failure(let error): throw error
		}
	}

	enum EncodeError: Error {
		case noFileId
	}

	static func makeRecord(_ value: FixtureRecord,
						   descriptions: [CanonicalDeveloperKey: FieldDescriptionMessage],
						   report: inout Report) -> RecordMessage {
		let leftRightBalance = value.leftRightBalance.map {
			LeftRightBalance(percentContribution: $0 & 0x7F, right: $0 & 0x80 != 0)
		}
		let torqueEffectiveness: TorqueEffectiveness? = (value.leftTorqueEffectiveness != nil || value.rightTorqueEffectiveness != nil)
			? TorqueEffectiveness(left: halfPercent(value.leftTorqueEffectiveness), right: halfPercent(value.rightTorqueEffectiveness))
			: nil
		let pedalSmoothness: PedalSmoothness? = (value.leftPedalSmoothness != nil || value.rightPedalSmoothness != nil)
			? PedalSmoothness(right: halfPercent(value.rightPedalSmoothness), left: halfPercent(value.leftPedalSmoothness), combined: nil)
			: nil

		let record = RecordMessage(timeStamp: time(value.timestamp),
								   position: position(value.positionLat, value.positionLong),
								   distance: value.distance.map { Measurement(value: Double($0) / 100, unit: UnitLength.meters) },
								   altitude: value.altitude.map { Measurement(value: Double($0) / 5 - 500, unit: UnitLength.meters) },
								   speed: value.speed.map { Measurement(value: Double($0) / 1000, unit: UnitSpeed.metersPerSecond) },
								   power: value.power.map { Measurement(value: Double($0), unit: UnitPower.watts) },
								   leftRightBalance: leftRightBalance,
								   gpsAccuracy: value.gpsAccuracy.map { Measurement(value: Double($0), unit: UnitLength.meters) },
								   verticalSpeed: value.verticalSpeed.map { Measurement(value: Double($0) / 1000, unit: UnitSpeed.metersPerSecond) },
								   heartRate: value.heartRate,
								   cadence: value.cadence,
								   grade: value.grade.map { Measurement(value: Double($0) / 100, unit: UnitPercent.percent) },
								   temperature: value.temperature.map { Measurement(value: Double($0), unit: UnitTemperature.celsius) },
								   torqueEffectiveness: torqueEffectiveness,
								   pedalSmoothness: pedalSmoothness)

		let message: RecordMessage = value.isPaused ? PausedMessage(converting: record) : record

		func add<T>(_ value: T?, _ key: CanonicalDeveloperKey, _ name: String) {
			guard let value, let description = descriptions[key] else { return }
			if message.addDeveloperData(value: value, fieldDescription: description) == false {
				report.failedDeveloperValues.append("\(value is [Any] ? "array " : "")\(name)")
			}
		}
		let keys = FixtureDeveloperKeys.self
		add(value.developer.radarRanges, keys.radarRanges, "radar_ranges")
		add(value.developer.radarSpeeds, keys.radarSpeeds, "radar_speeds")
		add(value.developer.radarCount, keys.radarCount, "radar_current")
		add(value.developer.wattsPerKilogram, keys.wattsPerKilogram, "watts_per_kg")
		add(value.developer.motorSpeed, keys.motorSpeed, "motor_speed")
		return message
	}

	// MARK: - Value helpers

	static func time(_ fitTime: UInt32) -> FitTime {
		FitTime(date: Date(timeIntervalSince1970: Double(fitTime) + fitEpoch))
	}

	static func localTime(_ fitTime: UInt32) -> FitTime {
		FitTime(date: Date(timeIntervalSince1970: Double(fitTime) + fitEpoch), isLocal: true)
	}

	static func seconds(_ milliseconds: UInt32) -> Measurement<UnitDuration> {
		Measurement(value: Double(milliseconds) / 1000, unit: UnitDuration.seconds)
	}

	static func halfPercent(_ raw: UInt8?) -> Measurement<UnitPercent>? {
		raw.map { Measurement(value: Double($0) / 2, unit: UnitPercent.percent) }
	}

	static func position(_ lat: Int32?, _ long: Int32?) -> Position? {
		guard let lat, let long else { return nil }
		let factor = 180 / 2_147_483_648.0
		return Position(latitude: Measurement(value: Double(lat) * factor, unit: UnitAngle.degrees),
						longitude: Measurement(value: Double(long) * factor, unit: UnitAngle.degrees))
	}

	static func baseType(_ type: FixtureBaseType) -> BaseType {
		switch type {
		case .uint8: .uint8
		case .sint16: .sint16
		case .uint16: .uint16
		case .string: .string
		case .float32: .float32
		}
	}
}
