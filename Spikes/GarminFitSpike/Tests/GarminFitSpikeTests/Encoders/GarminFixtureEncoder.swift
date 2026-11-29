//
//  GarminFixtureEncoder.swift
//  GarminFitSpikeTests
//

import Foundation
import FITSwiftSDK

/// Encodes the fixture with the Garmin FIT Swift SDK. It uses the typed setters, as app code would.
enum GarminFixtureEncoder {

	static func encode(_ fixture: SpikeActivityFixture) throws -> Data {
		let messages = try makeMessages(fixture)
		let encoder = Encoder()
		encoder.write(mesgs: messages)
		return encoder.close()
	}

	/// Makes the Garmin messages of the fixture, in file order.
	static func makeMessages(_ fixture: SpikeActivityFixture) throws -> [Mesg] {
		var developerDataIds: [UInt8: DeveloperDataIdMesg] = [:]
		var descriptions: [CanonicalDeveloperKey: FieldDescriptionMesg] = [:]
		var result: [Mesg] = []

		for message in fixture.messages {
			switch message {
			case .fileId(let value):
				let mesg = FileIdMesg()
				try mesg.setType(File(rawValue: value.type)!)
				try mesg.setManufacturer(Manufacturer(rawValue: value.manufacturer)!)
				try mesg.setProduct(value.product)
				try mesg.setSerialNumber(value.serialNumber)
				try mesg.setTimeCreated(DateTime(timestamp: value.timeCreated))
				try mesg.setProductName(value.productName)
				result.append(mesg)

			case .developerDataId(let value):
				let mesg = DeveloperDataIdMesg()
				for (index, byte) in value.applicationId.enumerated() {
					try mesg.setApplicationId(index: index, value: byte)
				}
				try mesg.setDeveloperDataIndex(value.dataIndex)
				try mesg.setApplicationVersion(value.applicationVersion)
				developerDataIds[value.dataIndex] = mesg
				result.append(mesg)

			case .fieldDescription(let value):
				let mesg = FieldDescriptionMesg()
				try mesg.setDeveloperDataIndex(value.dataIndex)
				try mesg.setFieldDefinitionNumber(value.fieldNumber)
				try mesg.setFitBaseTypeId(FitBaseType(rawValue: value.baseType.rawValue)!)
				try mesg.setFieldName(index: 0, value: value.name)
				if let units = value.units {
					try mesg.setUnits(index: 0, value: units)
				}
				try mesg.setNativeMesgNum(MesgNum(rawValue: value.nativeMessageNumber)!)
				descriptions[value.key] = mesg
				result.append(mesg)

			case .deviceInfo(let value):
				let mesg = DeviceInfoMesg()
				try mesg.setTimestamp(DateTime(timestamp: value.timestamp))
				try mesg.setDeviceIndex(value.deviceIndex)
				try mesg.setManufacturer(Manufacturer(rawValue: value.manufacturer)!)
				try mesg.setSerialNumber(value.serialNumber)
				try mesg.setProduct(value.product)
				try mesg.setSoftwareVersion(Double(value.softwareVersion) / 100)
				if let name = value.productName {
					try mesg.setProductName(name)
				}
				result.append(mesg)

			case .event(let value):
				let mesg = EventMesg()
				try mesg.setTimestamp(DateTime(timestamp: value.timestamp))
				try mesg.setEvent(Event(rawValue: value.event)!)
				try mesg.setEventType(EventType(rawValue: value.eventType)!)
				try mesg.setEventGroup(value.eventGroup)
				result.append(mesg)

			case .record(let value):
				result.append(try makeRecord(value, developerDataIds: developerDataIds, descriptions: descriptions))

			case .lap(let value):
				let mesg = LapMesg()
				try mesg.setMessageIndex(value.messageIndex)
				try mesg.setTimestamp(DateTime(timestamp: value.summary.timestamp))
				try mesg.setEvent(.lap)
				try mesg.setEventType(.stop)
				try mesg.setStartTime(DateTime(timestamp: value.summary.startTime))
				if let lat = value.summary.startPositionLat, let long = value.summary.startPositionLong {
					try mesg.setStartPositionLat(lat)
					try mesg.setStartPositionLong(long)
				}
				if let lat = value.endPositionLat, let long = value.endPositionLong {
					try mesg.setEndPositionLat(lat)
					try mesg.setEndPositionLong(long)
				}
				let summary = value.summary
				try mesg.setTotalElapsedTime(Double(summary.totalElapsedTime) / 1000)
				try mesg.setTotalTimerTime(Double(summary.totalTimerTime) / 1000)
				try mesg.setTotalDistance(Double(summary.totalDistance) / 100)
				try mesg.setTotalCalories(summary.totalCalories)
				try mesg.setAvgSpeed(Double(summary.averageSpeed) / 1000)
				try mesg.setMaxSpeed(Double(summary.maximumSpeed) / 1000)
				try mesg.setAvgHeartRate(summary.averageHeartRate)
				try mesg.setMaxHeartRate(summary.maximumHeartRate)
				try mesg.setAvgCadence(summary.averageCadence)
				try mesg.setMaxCadence(summary.maximumCadence)
				try mesg.setAvgPower(summary.averagePower)
				try mesg.setMaxPower(summary.maximumPower)
				try mesg.setTotalAscent(summary.totalAscent)
				try mesg.setTotalDescent(summary.totalDescent)
				try mesg.setLapTrigger(LapTrigger(rawValue: value.lapTrigger)!)
				try mesg.setSport(Sport(rawValue: value.sport)!)
				result.append(mesg)

			case .session(let value):
				let mesg = SessionMesg()
				let summary = value.summary
				try mesg.setMessageIndex(0)
				try mesg.setTimestamp(DateTime(timestamp: summary.timestamp))
				try mesg.setEvent(.session)
				try mesg.setEventType(.stop)
				try mesg.setStartTime(DateTime(timestamp: summary.startTime))
				if let lat = summary.startPositionLat, let long = summary.startPositionLong {
					try mesg.setStartPositionLat(lat)
					try mesg.setStartPositionLong(long)
				}
				try mesg.setSport(Sport(rawValue: value.sport)!)
				try mesg.setSubSport(SubSport(rawValue: value.subSport)!)
				try mesg.setTotalElapsedTime(Double(summary.totalElapsedTime) / 1000)
				try mesg.setTotalTimerTime(Double(summary.totalTimerTime) / 1000)
				try mesg.setTotalDistance(Double(summary.totalDistance) / 100)
				try mesg.setTotalCalories(summary.totalCalories)
				try mesg.setAvgSpeed(Double(summary.averageSpeed) / 1000)
				try mesg.setMaxSpeed(Double(summary.maximumSpeed) / 1000)
				try mesg.setAvgHeartRate(summary.averageHeartRate)
				try mesg.setMaxHeartRate(summary.maximumHeartRate)
				try mesg.setAvgCadence(summary.averageCadence)
				try mesg.setMaxCadence(summary.maximumCadence)
				try mesg.setAvgPower(summary.averagePower)
				try mesg.setMaxPower(summary.maximumPower)
				try mesg.setTotalAscent(summary.totalAscent)
				try mesg.setTotalDescent(summary.totalDescent)
				try mesg.setFirstLapIndex(value.firstLapIndex)
				try mesg.setNumLaps(value.numberOfLaps)
				try mesg.setTrainingStressScore(Double(value.trainingStressScore) / 10)
				try mesg.setIntensityFactor(Double(value.intensityFactor) / 1000)
				try mesg.setThresholdPower(value.thresholdPower)
				if let bikeName = value.bikeName {
					let field = try developerField(FixtureDeveloperKeys.bikeName, developerDataIds, descriptions)
					try field.setValue(index: 0, value: bikeName)
					mesg.setDeveloperField(field)
				}
				result.append(mesg)

			case .activity(let value):
				let mesg = ActivityMesg()
				try mesg.setTimestamp(DateTime(timestamp: value.timestamp))
				try mesg.setTotalTimerTime(Double(value.totalTimerTime) / 1000)
				try mesg.setNumSessions(value.numberOfSessions)
				try mesg.setType(Activity(rawValue: value.type)!)
				try mesg.setEvent(.activity)
				try mesg.setEventType(.stop)
				try mesg.setLocalTimestamp(value.localTimestamp)
				result.append(mesg)
			}
		}
		return result
	}

	/// Makes a Record. A Paused Record is a message 65280 with the Record fields.
	static func makeRecord(_ value: FixtureRecord,
						   developerDataIds: [UInt8: DeveloperDataIdMesg],
						   descriptions: [CanonicalDeveloperKey: FieldDescriptionMesg]) throws -> Mesg {
		let record = RecordMesg()
		try record.setTimestamp(DateTime(timestamp: value.timestamp))
		if let lat = value.positionLat { try record.setPositionLat(lat) }
		if let long = value.positionLong { try record.setPositionLong(long) }
		if let raw = value.altitude { try record.setAltitude(Double(raw) / 5 - 500) }
		if let raw = value.heartRate { try record.setHeartRate(raw) }
		if let raw = value.cadence { try record.setCadence(raw) }
		if let raw = value.distance { try record.setDistance(Double(raw) / 100) }
		if let raw = value.speed { try record.setSpeed(Double(raw) / 1000) }
		if let raw = value.power { try record.setPower(raw) }
		if let raw = value.grade { try record.setGrade(Double(raw) / 100) }
		if let raw = value.temperature { try record.setTemperature(raw) }
		if let raw = value.leftRightBalance { try record.setLeftRightBalance(raw) }
		if let raw = value.gpsAccuracy { try record.setGpsAccuracy(raw) }
		if let raw = value.verticalSpeed { try record.setVerticalSpeed(Double(raw) / 1000) }
		if let raw = value.leftTorqueEffectiveness { try record.setLeftTorqueEffectiveness(Double(raw) / 2) }
		if let raw = value.rightTorqueEffectiveness { try record.setRightTorqueEffectiveness(Double(raw) / 2) }
		if let raw = value.leftPedalSmoothness { try record.setLeftPedalSmoothness(Double(raw) / 2) }
		if let raw = value.rightPedalSmoothness { try record.setRightPedalSmoothness(Double(raw) / 2) }

		let mesg: Mesg
		if value.isPaused {
			mesg = Factory.createDefaultMesg(mesgName: "paused_record", mesgNum: 65280)
			for field in record.getFields() {
				mesg.setField(field: field)
			}
		} else {
			mesg = record
		}

		let keys = FixtureDeveloperKeys.self
		let developer = value.developer
		if let values = developer.radarRanges {
			let field = try developerField(keys.radarRanges, developerDataIds, descriptions)
			for (index, element) in values.enumerated() { try field.setValue(index: index, value: element) }
			mesg.setDeveloperField(field)
		}
		if let values = developer.radarSpeeds {
			let field = try developerField(keys.radarSpeeds, developerDataIds, descriptions)
			for (index, element) in values.enumerated() { try field.setValue(index: index, value: element) }
			mesg.setDeveloperField(field)
		}
		if let value = developer.radarCount {
			let field = try developerField(keys.radarCount, developerDataIds, descriptions)
			try field.setValue(index: 0, value: value)
			mesg.setDeveloperField(field)
		}
		if let value = developer.wattsPerKilogram {
			let field = try developerField(keys.wattsPerKilogram, developerDataIds, descriptions)
			try field.setValue(index: 0, value: value)
			mesg.setDeveloperField(field)
		}
		if let value = developer.motorSpeed {
			let field = try developerField(keys.motorSpeed, developerDataIds, descriptions)
			try field.setValue(index: 0, value: value)
			mesg.setDeveloperField(field)
		}
		return mesg
	}

	enum EncodeError: Error {
		case missingDeveloperDescription(CanonicalDeveloperKey)
	}

	private static func developerField(_ key: CanonicalDeveloperKey,
									   _ developerDataIds: [UInt8: DeveloperDataIdMesg],
									   _ descriptions: [CanonicalDeveloperKey: FieldDescriptionMesg]) throws -> DeveloperField {
		guard let developerDataId = developerDataIds[key.dataIndex], let description = descriptions[key] else {
			throw EncodeError.missingDeveloperDescription(key)
		}
		return DeveloperField(fieldDescription: description, developerDataIdMesg: developerDataId)
	}
}
