//
//  AGFitGarminNames.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK

/// Display names of FIT enum values.
///
/// The name is the name from `AGFitEnumNames`, so the text is the same as in AGFitCore 1.x (FitDataProtocol).
/// For a value that is not in those tables, the name is the Swift case name of the Garmin profile type,
/// for example "eBiking". For a value that neither knows, the result is nil, and the typed message has no value.
enum AGFitGarminNames {

	static func sport(_ value: Int) -> String? {
		AGFitEnumNames.sport[value] ?? UInt8(exactly: value).flatMap(Sport.init(rawValue:)).map(caseName)
	}

	static func subSport(_ value: Int) -> String? {
		AGFitEnumNames.subSport[value] ?? UInt8(exactly: value).flatMap(SubSport.init(rawValue:)).map(caseName)
	}

	static func event(_ value: Int) -> String? {
		AGFitEnumNames.event[value] ?? UInt8(exactly: value).flatMap(Event.init(rawValue:)).map(caseName)
	}

	static func eventType(_ value: Int) -> String? {
		AGFitEnumNames.eventType[value] ?? UInt8(exactly: value).flatMap(EventType.init(rawValue:)).map(caseName)
	}

	static func batteryStatus(_ value: Int) -> String? {
		AGFitEnumNames.batteryStatus[value] ?? UInt8(exactly: value).flatMap(BatteryStatus.init(rawValue:)).map(caseName)
	}

	static func sourceType(_ value: Int) -> String? {
		AGFitEnumNames.sourceType[value] ?? UInt8(exactly: value).flatMap(SourceType.init(rawValue:)).map(caseName)
	}

	static func antplusDeviceType(_ value: Int) -> String? {
		AGFitEnumNames.deviceType[value] ?? UInt8(exactly: value).flatMap(AntplusDeviceType.init(rawValue:)).map(caseName)
	}

	static func displayMeasure(_ value: Int) -> String? {
		AGFitEnumNames.displayMeasure[value] ?? UInt8(exactly: value).flatMap(DisplayMeasure.init(rawValue:)).map(caseName)
	}

	/// The manufacturer name. A manufacturer that is not in the table is "Unknown", as in AGFitCore 1.x.
	static func manufacturer(_ value: Int) -> String {
		AGFitEnumNames.manufacturer[value] ?? "Unknown"
	}

	/// The Swift case name, for example "indoorCycling".
	static func caseName<T>(_ value: T) -> String {
		String(describing: value)
	}
}
