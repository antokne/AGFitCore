//
//  AGFitWriterTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 7/06/23.
//

import XCTest
@testable import AGFitCore

/// Tests the `append` functions of `AGFitWriter` and the developer data that a new recording writes.
final class AGFitWriterTests: XCTestCase {

	private var tempURLs: [URL] = []

	override func tearDown() {
		for url in tempURLs {
			try? FileManager.default.removeItem(at: url)
		}
		tempURLs = []
	}

	func testAddMessage() throws {
		let fitWriter = AGFitWriter(fileURL: try temporaryURL())
		fitWriter.append(AGFitMessage.deviceInfo(timestamp: .now))
		XCTAssertEqual(1, fitWriter.messages.count)
	}

	func testWriteFit() throws {
		let fitFile = try XCTUnwrap(URL.fitURL(name: "2022-01-05-12-09-29", ext: "fit"))
		let fitFileReader = AGFitReader(fileUrl: fitFile)
		fitFileReader.read()
		let messageCount = fitFileReader.messages.count

		let url = try temporaryURL()
		let fitWriter = AGFitWriter(fileURL: url)
		fitFileReader.messages.forEach(fitWriter.append)
		XCTAssertEqual(messageCount, fitWriter.messages.count)
		XCTAssertNil(fitWriter.write())

		let fitFileReader2 = AGFitReader(fileUrl: url)
		fitFileReader2.read()
		XCTAssertEqual(messageCount, fitFileReader2.messages.count)
	}

	func testWriteWithoutFileIdFails() throws {
		let fitWriter = AGFitWriter(fileURL: try temporaryURL())
		fitWriter.append(AGFitMessage.deviceInfo(timestamp: .now))
		guard case .NoFileIdMessage? = fitWriter.write() else {
			return XCTFail("Expected NoFileIdMessage")
		}
	}

	/// A new Session keeps its values after a save, also the training stress score and the intensity factor.
	func testNewSessionSavesAndReadsBack() throws {
		let start = Date(timeIntervalSince1970: 1_700_000_000)
		let session = AGFitSession(startTime: start,
								   sport: .cycling,
								   totalTimerTime: 3_600,
								   totalDistance: Measurement(value: 30_000, unit: .meters),
								   averagePower: 200,
								   normalizedPower: 210,
								   thresholdPower: 250,
								   trainingStressScore: 70.5,
								   intensityFactor: 0.84)

		let url = try temporaryURL()
		let fitWriter = AGFitWriter(fileURL: url)
		fitWriter.append(AGFitFileId(productName: "Test", creationDate: start).message)
		fitWriter.append(session.message)
		XCTAssertNil(fitWriter.write())

		let reader = AGFitReader(fileUrl: url)
		reader.read()
		let saved = try XCTUnwrap(reader.messages.lazy.compactMap(AGFitSession.init).first)
		XCTAssertEqual(saved.startTime, start)
		XCTAssertEqual(saved.sportType, .cycling)
		XCTAssertEqual(try XCTUnwrap(saved.totalTimerTime?.value), 3_600, accuracy: 0.001)
		XCTAssertEqual(try XCTUnwrap(saved.totalDistance?.value), 30_000, accuracy: 0.01)
		XCTAssertEqual(try XCTUnwrap(saved.trainingStressScore?.value), 70.5, accuracy: 0.05)
		XCTAssertEqual(try XCTUnwrap(saved.intensityFactor?.value), 0.84, accuracy: 0.0005)
	}

	func testWriteDevDataFields() throws {
		let fieldDescription = AGFitFieldDescription(name: "Test field 1",
													 developerDataIndex: 0,
													 fieldDefinitionNumber: 0,
													 messageNumber: 20,
													 units: "g",
													 baseType: .uint8)
		let record = AGFitRecord(timestamp: .now)
		XCTAssertTrue(record.message.addDeveloperData(UInt8(8), field: fieldDescription))

		let url = try temporaryURL()
		let fitWriter = AGFitWriter(fileURL: url)
		fitWriter.append(AGFitFileId(productName: "Bob", creationDate: .now).message)
		fitWriter.append(AGFitDeveloperDataId(dataIndex: 0))
		fitWriter.append(fieldDescription)
		fitWriter.append(record.message)
		XCTAssertNil(fitWriter.write())

		let fitFileReader2 = AGFitReader(fileUrl: url)
		fitFileReader2.read()
		// File ID, developer data ID and Record. The field description is not in the messages.
		XCTAssertEqual(3, fitFileReader2.messages.count)

		let recordMessages = fitFileReader2.messages.filter { $0.kind == .record }
		XCTAssertEqual(recordMessages.count, 1)
		let loadedRecordMessage = try XCTUnwrap(recordMessages.first)
		XCTAssertEqual(loadedRecordMessage.developerValues.count, 1)

		let devField = loadedRecordMessage.developerValues[0]
		XCTAssertEqual(devField.fieldName, "Test field 1")
		XCTAssertEqual(devField.units, "g")
		XCTAssertEqual(try XCTUnwrap(devField.value as? Double), 8)
	}

	func testWriteRadarDevDataFields() throws {
		var fields = AGFitRecord.radarFieldDescriptions()
		let radarRangesField = fields[0]
		let radarSpeedsField = fields[1]
		let radarCurrentField = fields[2]
		let passingSpeedField = fields[3]
		let passingSpeedAbsField = fields[4]

		let radarTotalField = AGFitFieldDescription(name: "radar_total", developerDataIndex: 0,
													fieldDefinitionNumber: 3, messageNumber: 18, baseType: .uint16)
		let radarLapField = AGFitFieldDescription(name: "radar_lap", developerDataIndex: 0,
												  fieldDefinitionNumber: 4, messageNumber: 19, baseType: .uint16)
		fields.append(radarTotalField)
		fields.append(radarLapField)

		let record = AGFitRecord(timestamp: .now, latitude: -37.773218, longitude: 175.287636)

		let rangeValues: [Int16] = [23, 34, 0, 0, 0, 0, 0, 0]
		XCTAssertTrue(record.message.addDeveloperData(rangeValues, field: radarRangesField))

		let speedValues: [UInt8] = [50, 55, 0, 0, 0, 0, 0, 0]
		XCTAssertTrue(record.message.addDeveloperData(speedValues, field: radarSpeedsField))

		let currentValue: UInt16 = 2
		XCTAssertTrue(record.message.addDeveloperData(currentValue, field: radarCurrentField))

		let passingSpeed: UInt8 = 24
		XCTAssertTrue(record.message.addDeveloperData(passingSpeed, field: passingSpeedField))

		let passingSpeedAbs: UInt8 = 20
		XCTAssertTrue(record.message.addDeveloperData(passingSpeedAbs, field: passingSpeedAbsField))

		let now = Date.now
		let lapMessage = AGFitMessage.lap(timestamp: now, startTime: now, totalElapsedTime: 0, totalTimerTime: 0)
		let radarLapTotalValue: UInt16 = 56
		XCTAssertTrue(lapMessage.addDeveloperData(radarLapTotalValue, field: radarLapField))

		let sessionMessage = AGFitMessage.session(timestamp: now, startTime: now, totalElapsedTime: 0, totalTimerTime: 0)
		let radarTotalValue: UInt16 = 120
		XCTAssertTrue(sessionMessage.addDeveloperData(radarTotalValue, field: radarTotalField))

		let url = try temporaryURL()
		let fitWriter = AGFitWriter(fileURL: url)
		fitWriter.append(AGFitFileId(productName: "Bob", creationDate: now).message)
		fitWriter.append(AGFitDeveloperDataId(dataIndex: 0))
		fields.forEach(fitWriter.append)
		fitWriter.append(record.message)
		fitWriter.append(lapMessage)
		fitWriter.append(sessionMessage)
		XCTAssertNil(fitWriter.write())

		let fitFileReader2 = AGFitReader(fileUrl: url)
		fitFileReader2.read()
		XCTAssertEqual(5, fitFileReader2.messages.count)

		let recordMessages = fitFileReader2.messages.filter { $0.kind == .record }
		XCTAssertEqual(recordMessages.count, 1)
		let loadedRecordMessage = try XCTUnwrap(recordMessages.first)
		XCTAssertEqual(loadedRecordMessage.developerValues.count, 5)

		var devField = loadedRecordMessage.developerValues[0]
		XCTAssertEqual(devField.fieldName, "radar_ranges")
		XCTAssertEqual(try XCTUnwrap(devField.value as? [Int16]), rangeValues)

		devField = loadedRecordMessage.developerValues[1]
		XCTAssertEqual(devField.fieldName, "radar_speeds")
		XCTAssertEqual(try XCTUnwrap(devField.value as? [UInt8]), speedValues)

		devField = loadedRecordMessage.developerValues[2]
		XCTAssertEqual(devField.fieldName, "radar_current")
		XCTAssertEqual(UInt16(try XCTUnwrap(devField.value as? Double)), currentValue)

		devField = loadedRecordMessage.developerValues[3]
		XCTAssertEqual(devField.fieldName, "passing_speed")
		XCTAssertEqual(UInt8(try XCTUnwrap(devField.value as? Double)), passingSpeed)

		devField = loadedRecordMessage.developerValues[4]
		XCTAssertEqual(devField.fieldName, "passing_speedabs")
		XCTAssertEqual(UInt8(try XCTUnwrap(devField.value as? Double)), passingSpeedAbs)

		let lapMessages = fitFileReader2.messages.filter { $0.kind == .lap }
		XCTAssertEqual(lapMessages.count, 1)
		let loadedLapMessage = try XCTUnwrap(lapMessages.first)
		XCTAssertEqual(loadedLapMessage.developerValues.count, 1)
		devField = loadedLapMessage.developerValues[0]
		XCTAssertEqual(devField.fieldName, "radar_lap")
		XCTAssertEqual(UInt16(try XCTUnwrap(devField.value as? Double)), radarLapTotalValue)

		let sessionMessages = fitFileReader2.messages.filter { $0.kind == .session }
		XCTAssertEqual(sessionMessages.count, 1)
		let loadedSessionMessage = try XCTUnwrap(sessionMessages.first)
		XCTAssertEqual(loadedSessionMessage.developerValues.count, 1)
		devField = loadedSessionMessage.developerValues[0]
		XCTAssertEqual(devField.fieldName, "radar_total")
		XCTAssertEqual(UInt16(try XCTUnwrap(devField.value as? Double)), radarTotalValue)
	}

	// MARK: - Helpers

	private func temporaryURL() throws -> URL {
		let url = try XCTUnwrap(URL.tempFitFile())
		tempURLs.append(url)
		return url
	}
}
