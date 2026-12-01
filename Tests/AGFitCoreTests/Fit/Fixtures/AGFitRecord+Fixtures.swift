//
//  AGFitRecord+Fixtures.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 7/06/23.
//

import Foundation
import XCTest
@testable import AGFitCore

extension AGFitRecord {

	/// The five radar developer field descriptions of a Record, as Veloscope writes them (developer data index 0).
	static func radarFieldDescriptions() -> [AGFitFieldDescription] {
		[
			AGFitFieldDescription(name: "radar_ranges", developerDataIndex: 0,
								  fieldDefinitionNumber: AGFitDeveloperData.RadarRangeFieldId, messageNumber: 20, baseType: .sint16),
			AGFitFieldDescription(name: "radar_speeds", developerDataIndex: 0,
								  fieldDefinitionNumber: AGFitDeveloperData.RadarSpeedFieldId, messageNumber: 20, baseType: .uint8),
			AGFitFieldDescription(name: "radar_current", developerDataIndex: 0,
								  fieldDefinitionNumber: AGFitDeveloperData.RadarCountFieldId, messageNumber: 20, baseType: .uint16),
			AGFitFieldDescription(name: "passing_speed", developerDataIndex: 0,
								  fieldDefinitionNumber: AGFitDeveloperData.RadarPassingSpeedFieldId, messageNumber: 20, baseType: .uint8),
			AGFitFieldDescription(name: "passing_speedabs", developerDataIndex: 0,
								  fieldDefinitionNumber: AGFitDeveloperData.RadarPassingSpeedAbsFieldId, messageNumber: 20, baseType: .uint8)
		]
	}

	/// Writes a file with the message and the field descriptions, and reads the message back.
	///
	/// The read gives the developer values that the decoder gets from the file.
	static func encodeDecode(message: AGFitMessage, fieldDescriptions: [AGFitFieldDescription]) throws -> AGFitMessage? {
		let url = try XCTUnwrap(URL.tempFitFile())
		defer { try? FileManager.default.removeItem(at: url) }

		let writer = AGFitWriter(fileURL: url)
		writer.append(AGFitFileId(productName: "Test", creationDate: Date()).message)
		writer.append(AGFitDeveloperDataId(dataIndex: 0))
		fieldDescriptions.forEach(writer.append)
		writer.append(message)
		if let error = writer.write() {
			XCTFail("Write failed: \(error)")
			return nil
		}

		let reader = AGFitReader(fileUrl: url)
		reader.read()
		return reader.messages.first { $0.globalNumber == message.globalNumber }
	}
}
