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
	/// A Wahoo route (course) with 46 course points: Edition Zero Mains 2022.
	case route = "edition-zero-mains-2022-route"

	var url: URL {
		get throws { try XCTUnwrap(URL.fitURL(name: rawValue, ext: "fit"), "No resource \(rawValue).fit") }
	}

	/// Reads the file as FitViewer does: with unknown messages and Paused Records.
	/// Reads the fixture with all messages. The backend does not depend on `AGFIT_BACKEND`.
	func read(backend: AGFitBackend = .fitDataProtocol) throws -> AGFitReader {
		let reader = AGFitReader(fileUrl: try url, keepsUnknownMessages: true, backend: backend)
		reader.read()
		XCTAssertFalse(reader.messages.isEmpty, "No messages in \(rawValue)")
		return reader
	}
}
