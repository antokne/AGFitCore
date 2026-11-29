//
//  SdkBehaviourTests.swift
//  GarminFitSpikeTests
//

import Foundation
import Testing
import FITSwiftSDK

/// Q5 and Q9: decoder behavior for damaged files, and the field-level API.
@Suite(.serialized)
struct SdkBehaviourTests {

	@Test func damagedFiles() throws {
		let original = try SpikeSupport.resource("2026-11-27-033717-ELEMNT-ROAM-2373-556-0.fit")
		let full = SpikeSaving.garminRead(original).count

		var badCrc = original
		badCrc[badCrc.count - 1] ^= 0xFF
		let crcStrict = GarminCanonicalDecoder.decode(badCrc, checksCrc: true)
		let crcIgnored = GarminCanonicalDecoder.decode(badCrc, checksCrc: false)
		let forkCrc = ForkCanonicalDecoder.decode(badCrc)

		let truncated = original.prefix(original.count / 2)
		let garminTruncated = GarminCanonicalDecoder.decode(Data(truncated), checksCrc: false)
		let forkTruncated = ForkCanonicalDecoder.decode(Data(truncated))

		var text = "# Damaged files (ELEMNT ROAM file, \(full) messages)\n\n"
		text += "| case | Garmin messages | Garmin error | fork messages | fork error |\n|---|---|---|---|---|\n"
		text += "| bad file CRC | \(crcStrict.messages.count) | \(crcStrict.error.map { "\($0)" } ?? "none") (CRC check on) | \(forkCrc.rawMessages.count) | \(forkCrc.error.map { "\($0)" } ?? "none") |\n"
		text += "| bad file CRC, error ignored | \(crcIgnored.messages.count) | \(crcIgnored.error.map { "\($0)" } ?? "none") | | |\n"
		text += "| file cut at 50 % | \(garminTruncated.messages.count) | \(garminTruncated.error.map { "\($0)" } ?? "none") | \(forkTruncated.rawMessages.count) | \(forkTruncated.error.map { "\($0)" } ?? "none") |\n"
		SpikeSupport.writeReport(text, name: "damaged-files.md")

		// The Garmin decoder sends all messages before it checks the CRC.
		#expect(crcStrict.messages.count == full)
		#expect(crcIgnored.error == nil)
		// A cut file: the messages before the cut are kept.
		#expect(garminTruncated.messages.count > full / 3)
	}

	@Test func fieldLevelApi() throws {
		let data = try SpikeSupport.resource("2026-11-27-033717-ELEMNT-ROAM-2373-556-0.fit")
		let messages = SpikeSaving.garminRead(data)
		var text = "# Field-level API (Q9)\n\n"
		for number in [UInt16(0), 18, 20, 65280] {
			guard let mesg = messages.first(where: { $0.mesgNum == number }) else { continue }
			text += "## \(mesg.name) (\(mesg.mesgNum))\n\n| num | name | units | value | raw |\n|---|---|---|---|---|\n"
			for field in mesg.getFields().prefix(12) {
				text += "| \(field.getNum()) | \(field.getName()) | \(field.getUnits()) | \(field.getValue().map { "\($0)" } ?? "nil") | \(field.getRawValue(index: 0).map { "\($0)" } ?? "nil") |\n"
			}
			for field in mesg.developerFields.prefix(4) {
				text += "| dev \(field.developerFieldDefinition.developerDataIndex)/\(field.getNum()) | \(field.getName()) | \(field.getUnits()) | \(field.getValue().map { "\($0)" } ?? "nil") | |\n"
			}
			text += "\n"
		}
		SpikeSupport.writeReport(text, name: "field-api.md")
		#expect(messages.contains { $0.mesgNum == 20 && $0.getField(fieldName: "HeartRate") != nil })
	}
}
