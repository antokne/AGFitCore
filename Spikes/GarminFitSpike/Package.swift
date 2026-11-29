// swift-tools-version: 6.0

import PackageDescription

/// Spike package. It compares FitDataProtocol (the fork) with the Garmin FIT Swift SDK.
///
/// This package is separate from AGFitCore, so the AGFitCore production code does not change.
let package = Package(
	name: "GarminFitSpike",
	platforms: [
		.macOS(.v13),
	],
	dependencies: [
		.package(path: "../.."),
		.package(url: "https://github.com/antokne/FitDataProtocol", branch: "master"),
		.package(url: "https://github.com/garmin/fit-swift-sdk.git", branch: "main"),
		.package(url: "https://github.com/FitnessKit/FitnessUnits", from: "3.1.0"),
		.package(url: "https://github.com/FitnessKit/AntMessageProtocol", from: "1.1.1"),
	],
	targets: [
		.testTarget(
			name: "GarminFitSpikeTests",
			dependencies: [
				.product(name: "AGFitCore", package: "AGFitCore"),
				.product(name: "FitDataProtocol", package: "FitDataProtocol"),
				.product(name: "FITSwiftSDK", package: "fit-swift-sdk"),
				.product(name: "FitnessUnits", package: "FitnessUnits"),
				.product(name: "AntMessageProtocol", package: "AntMessageProtocol"),
			],
			resources: [
				.copy("Resources"),
			]
		),
	],
	swiftLanguageModes: [.v5]
)
