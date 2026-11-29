//
//  AGFitGoldenFileTests.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import XCTest
import FitDataProtocol
@testable import AGFitCore

/// Golden tests for each fixture file (migration plan, Phase 1, steps 1 to 4).
///
/// Each test compares the file snapshot with `Golden/Snapshots/<file>.json`.
/// A test can change a snapshot only when the new result is more correct. Record each such change in the plan.
final class AGFitGoldenFileTests: XCTestCase {

	private var savedEnvironment: AGFitGoldenEnvironment.Saved?

	override func setUp() {
		savedEnvironment = AGFitGoldenEnvironment.pin()
	}

	override func tearDown() {
		savedEnvironment?.restore()
	}

	func testWahoo2022() throws { try assertGolden(.wahoo2022) }
	func testStradale() throws { try assertGolden(.stradale) }
	func testVeloscope() throws { try assertGolden(.veloscope) }
	func testElemntRoam() throws { try assertGolden(.elemntRoam) }
	func testRadarDisconnected() throws { try assertGolden(.radarDisconnected) }

	/// The snapshot does not change when you make it two times from the same file.
	func testSnapshotIsRepeatable() throws {
		let first = AGFitGoldenFileSnapshot(messages: try AGFitFixture.elemntRoam.read().messages)
		// The Activity view model changed the formatter time zone. Set it again, as for a new test.
		// tearDown restores the time zones from setUp.
		_ = AGFitGoldenEnvironment.pin()
		let second = AGFitGoldenFileSnapshot(messages: try AGFitFixture.elemntRoam.read().messages)
		XCTAssertEqual(second.differences(from: first), [])
	}

	private func assertGolden(_ fixture: AGFitFixture, line: UInt = #line) throws {
		let snapshot = AGFitGoldenFileSnapshot(messages: try fixture.read().messages)
		try AGFitGoldenStore.assertMatches(snapshot, name: fixture.rawValue, line: line)
	}
}
