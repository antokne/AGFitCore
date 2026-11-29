//
//  AGFitGoldenSnapshotProtocol.swift
//  AGFitCoreTests
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation

/// A snapshot that `AGFitGoldenStore` can record and compare.
protocol AGFitGoldenSnapshotProtocol: Decodable {
	var environment: AGFitGoldenEnvironment { get }

	/// The snapshot as JSON text in the line format of `AGFitGoldenJSON`.
	func jsonText() throws -> String

	/// One line for each difference from the recorded snapshot. Empty when they are the same.
	func differences(from expected: Self) -> [String]
}
