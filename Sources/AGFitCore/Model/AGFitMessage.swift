//
//  AGFitMessage.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol

/// One decoded FIT message.
///
/// The app gets all FIT messages through this type, and does not import a FIT library.
/// Now a `FitDataProtocol` message backs it. The migration plan (Phase 3) adds a Garmin FIT SDK backend.
public final class AGFitMessage {

	/// The fork message that backs this message. Only AGFitCore can use it.
	let fitMessage: FitMessage

	init(_ fitMessage: FitMessage) {
		self.fitMessage = fitMessage
	}

	// MARK: - Identity

	/// The global message number.
	public var globalNumber: UInt16 {
		fitMessage.globalNumber
	}

	/// The kind of the message.
	public var kind: AGFitMessageKind {
		switch fitMessage {
		case is PausedMessage: .pausedRecord
		case is RecordMessage: .record
		case is FileIdMessage: .fileId
		case is EventMessage: .event
		case is LapMessage: .lap
		case is SessionMessage: .session
		case is ActivityMessage: .activity
		case is DeviceInfoMessage: .deviceInfo
		case is CourseMessage: .course
		case is CoursePointMessage: .coursePoint
		case is SegmentLapMessage: .segmentLap
		case is HeartRateZoneMessage: .heartRateZone
		case is PowerZoneMessage: .powerZone
		case is UserProfileMessage: .userProfile
		case is DeveloperDataIdMessage: .developerDataId
		case is UnknownMessage: .unknown
		default: .other
		}
	}

	/// True for an Event message with the timer event (event 0).
	public var isTimerEvent: Bool {
		(fitMessage as? EventMessage)?.event == .timer
	}

	/// True when the message is in big-endian byte order.
	public var isBigEndian: Bool {
		fitMessage.byteOrder == .big
	}

	// MARK: - Text

	/// The display name of the message type, for example "Record" or "Unknown 288".
	public var name: String {
		fitMessage.name
	}

	/// All field values of the message as one line of text.
	public var summary: String {
		fitMessage.summary ?? ""
	}

	/// True when the message type has a field list (`nameValues`).
	/// For other message types, `summary` is "Sorry, not implemented yet."
	public var hasNameValues: Bool {
		fitMessage is FitMessageSpecificAdditions
	}

	/// The name, value and unit of each field, in display order.
	public var nameValues: [NameValueUnitType] {
		(fitMessage as? FitMessageSpecificAdditions)?.nameValues ?? []
	}

	/// The `nameValues` names, each with a comma after it. For CSV export.
	public var namesCommaSeparated: String {
		fitMessage.namesCommaSeparated
	}

	/// The `nameValues` values, each with a comma after it. For CSV export.
	public var valuesCommaSeparated: String {
		fitMessage.valuesCommaSeparated
	}

	/// The developer field values as one line of text.
	public var devDataFields: String {
		fitMessage.devDataFields ?? ""
	}

	/// True when the message has valid data.
	public var isValid: Bool {
		fitMessage.isValid()
	}

	/// Why the message is not valid. Empty for a valid message.
	public var invalidReason: String {
		fitMessage.invalidReason
	}

	// MARK: - Raw fields

	/// The field numbers of the message, in the order of the definition message.
	public var fieldNumbers: [UInt8] {
		fitMessage.fieldNumbers
	}

	/// The stored bytes of a field.
	public func rawData(for fieldNumber: UInt8) -> Data? {
		fitMessage.rawData(for: fieldNumber)
	}

	/// The stored value of a numeric field, with no scale and no offset.
	public func rawNumericValue(for fieldNumber: UInt8) -> Double? {
		fitMessage.rawNumericValue(for: fieldNumber)
	}

	/// The decoded developer field values.
	public var developerValues: [AGFitDeveloperValue] {
		fitMessage.developerValues.map { AGFitDeveloperValue(fieldName: $0.fieldName, units: $0.units, value: $0.value) }
	}
}

extension Array where Element == AGFitMessage {
	/// The fork messages that back the messages.
	var fitMessages: [FitMessage] {
		map(\.fitMessage)
	}
}
