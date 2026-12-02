//
//  AGFitDeviceViewModelTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 2/12/26.
//

import XCTest
@testable import AGFitCore

/// Tests the battery values of a device: the developer field "charge", as Wahoo devices write it.
final class AGFitDeviceViewModelTests: XCTestCase {

	private let start = Date(timeIntervalSince1970: 1_700_000_000)

	func testBatteryChargeIsTheBatteryPercent() {
		let deviceInfo = AGFitDeviceInfo(timestamp: start, deviceIndex: 0, batteryCharge: 80)
		XCTAssertEqual(deviceInfo.batteryPercent, 80)
	}

	func testNoBatteryChargeHasNoBatteryPercent() {
		XCTAssertNil(AGFitDeviceInfo(timestamp: start, deviceIndex: 0).batteryPercent)
	}

	/// 90 % to 80 % in one hour: 10 %/hr, and 80 % left is an estimate of 8 hours.
	func testBatteryUsageAndEstimate() throws {
		let config = AGFitConfigViewModel()
		config.addDeviceInfo(AGFitDeviceInfo(timestamp: start, deviceIndex: 0, batteryCharge: 90))
		config.addDeviceInfo(AGFitDeviceInfo(timestamp: start.addingTimeInterval(3_600), deviceIndex: 0, batteryCharge: 80))

		let device = try XCTUnwrap(config.devices[0])
		XCTAssertEqual(device.batteryState, "80%")
		XCTAssertEqual(device.batteryUsage, "10.00%/hr")
		XCTAssertEqual(device.batteryEstimate, "8.00hrs")
	}

	/// A file with the charge field and its description saves and reads back with the battery percent.
	func testBatteryChargeSavesAndReadsBack() throws {
		let url = try XCTUnwrap(URL.tempFitFile())
		defer { try? FileManager.default.removeItem(at: url) }

		let writer = AGFitWriter(fileURL: url)
		writer.append(AGFitFileId(productName: "Test", creationDate: start).message)
		writer.append(AGFitDeveloperDataId(dataIndex: 1))
		writer.append(AGFitDeviceInfo.chargeFieldDescription())
		writer.append(AGFitDeviceInfo(timestamp: start, deviceIndex: 0, batteryCharge: 75).message)
		XCTAssertNil(writer.write())

		let reader = AGFitReader(fileUrl: url)
		reader.read()
		let deviceInfo = try XCTUnwrap(reader.messages.lazy.compactMap(AGFitDeviceInfo.init).first)
		XCTAssertEqual(deviceInfo.batteryPercent, 75)
		XCTAssertEqual(deviceInfo.message.devDataFields, "charge:75.0% ")
	}
}
