//
//  AGFitFixture.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import XCTest
import FitDataProtocol
@testable import AGFitCore

/// The FIT files in `Resources`.
enum AGFitFixture: String, CaseIterable {
	case wahoo2022 = "2022-01-05-12-09-29"
	case stradale = "2023-06-21-111726-Stradale"
	case veloscope = "2023-06-23-164718-Veloscope"
	case elemntRoam = "2026-11-27-033717-ELEMNT-ROAM-2373-556-0"
	case radarDisconnected = "radar-disconnected"

	var url: URL {
		get throws { try XCTUnwrap(URL.fitURL(name: rawValue, ext: "fit"), "No resource \(rawValue).fit") }
	}

	/// Reads the file as FitViewer does: with unknown messages and Paused Records.
	func read() throws -> AGFitReader {
		let reader = AGFitReader(fileUrl: try url, keepsUnknownMessages: true)
		reader.read()
		XCTAssertFalse(reader.messages.isEmpty, "No messages in \(rawValue)")
		return reader
	}
}
