//
//  AGFitGoldenStore.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import XCTest

/// Records and compares golden snapshot files in `Golden/Snapshots`.
///
/// The snapshot files are in the source tree, not in the test bundle. `Package.swift` excludes the folder.
///
/// To record all snapshots again, set `AGFIT_RECORD_GOLDEN=1` and run the tests.
/// When a snapshot file does not exist, the test records it.
/// A test that records a snapshot fails, so that you check the new file with `git diff`.
enum AGFitGoldenStore {

	static let recordVariable = "AGFIT_RECORD_GOLDEN"

	/// The folder of the snapshot files, next to this source file.
	static var folder: URL {
		URL(fileURLWithPath: #filePath).deletingLastPathComponent().appending(path: "Snapshots")
	}

	static var isRecording: Bool {
		ProcessInfo.processInfo.environment[recordVariable] == "1"
	}

	/// Compares `actual` with the recorded snapshot `name`, or records it.
	///
	/// When the locale of the snapshot is not the current locale, the test is skipped.
	/// `AGFormatter` uses the process locale for units and numbers.
	static func assertMatches<T: AGFitGoldenSnapshotProtocol>(
		_ actual: T,
		name: String,
		file: StaticString = #filePath,
		line: UInt = #line
	) throws {
		let url = folder.appending(path: name + ".json")

		if isRecording || FileManager.default.fileExists(atPath: url.path) == false {
			try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
			try actual.jsonText().write(to: url, atomically: true, encoding: .utf8)
			XCTFail("Recorded \(url.lastPathComponent). Check the file, then run the test again.", file: file, line: line)
			return
		}

		let expected = try JSONDecoder().decode(T.self, from: Data(contentsOf: url))
		if expected.environment != actual.environment {
			throw XCTSkip("\(name): the snapshot uses \(expected.environment), but this run uses \(actual.environment).")
		}

		let differences = actual.differences(from: expected)
		guard differences.isEmpty == false else { return }

		let actualURL = FileManager.default.temporaryDirectory.appending(path: name + ".actual.json")
		try? actual.jsonText().write(to: actualURL, atomically: true, encoding: .utf8)
		XCTFail("""
			\(name): \(differences.count) differences. The new snapshot is at \(actualURL.path).
			\(differences.prefix(20).joined(separator: "\n"))
			""", file: file, line: line)
	}
}
