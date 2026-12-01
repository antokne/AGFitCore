//
//  AGFitMessage.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FITSwiftSDK

/// One decoded FIT message.
///
/// The app gets all FIT messages through this type, and does not import a FIT library.
///
/// A typed message in `Model/Messages` (for example `AGFitRecord`) wraps one `AGFitMessage` of its kind.
/// It gives the fields of that message type with Swift types, and it can make a new message.
/// It does not keep data of its own.
///
/// A Garmin FIT Swift SDK message backs it.
public final class AGFitMessage {

	/// The Garmin message that backs this message. Only AGFitCore can use it.
	let garminMessage: AGFitGarminMessage

	init(_ garminMessage: AGFitGarminMessage) {
		self.garminMessage = garminMessage
	}

	// MARK: - Identity

	/// The global message number.
	public var globalNumber: UInt16 {
		garminMessage.globalNumber
	}

	/// The kind of the message.
	public var kind: AGFitMessageKind {
		Self.kind(of: garminMessage)
	}

	/// The kind of a Garmin message, from its global message number.
	private static func kind(of message: AGFitGarminMessage) -> AGFitMessageKind {
		switch message.globalNumber {
		case AGFitGarminMessage.pausedRecordNumber: .pausedRecord
		case _ where message.isUnknown: .unknown
		case MesgNum.record.rawValue: .record
		case MesgNum.fileId.rawValue: .fileId
		case MesgNum.event.rawValue: .event
		case MesgNum.lap.rawValue: .lap
		case MesgNum.session.rawValue: .session
		case MesgNum.activity.rawValue: .activity
		case MesgNum.deviceInfo.rawValue: .deviceInfo
		case MesgNum.course.rawValue: .course
		case MesgNum.coursePoint.rawValue: .coursePoint
		case MesgNum.segmentLap.rawValue: .segmentLap
		case MesgNum.hrZone.rawValue: .heartRateZone
		case MesgNum.powerZone.rawValue: .powerZone
		case MesgNum.userProfile.rawValue: .userProfile
		case MesgNum.developerDataId.rawValue: .developerDataId
		case MesgNum.sport.rawValue: .sport
		case MesgNum.workout.rawValue: .workout
		case MesgNum.deviceSettings.rawValue: .deviceSettings
		default: .other
		}
	}

	/// True for an Event message with the timer event (event 0).
	public var isTimerEvent: Bool {
		kind == .event && garminMessage.integer(EventMesg.eventFieldNum, as: UInt8.self) == FITSwiftSDK.Event.timer.rawValue
	}

	/// True when the message is in big-endian byte order.
	public var isBigEndian: Bool {
		garminMessage.isBigEndian
	}

	// MARK: - Text

	/// The typed message that gives the text of this message type, if any.
	var display: AGFitMessageDisplay? {
		switch kind {
		case .record, .pausedRecord: AGFitRecord(self)
		case .fileId: AGFitFileId(self)
		case .event: AGFitEvent(self)
		case .lap: AGFitLap(self)
		case .session: AGFitSession(self)
		case .activity: AGFitActivity(self)
		case .deviceInfo: AGFitDeviceInfo(self)
		case .course: AGFitCourse(self)
		case .coursePoint: AGFitCoursePoint(self)
		case .segmentLap: AGFitSegmentLap(self)
		case .heartRateZone: AGFitHeartRateZone(self)
		case .powerZone: AGFitPowerZone(self)
		case .developerDataId: AGFitDeveloperDataId(self)
		case .sport: AGFitSportMessage(self)
		case .workout: AGFitWorkout(self)
		case .deviceSettings: AGFitDeviceSettings(self)
		case .userProfile, .unknown, .other: nil
		}
	}

	/// The display name of the message type, for example "Record" or "Unknown 288".
	public var name: String {
		if let display {
			return display.messageName
		}
		if kind == .unknown {
			return "Unknown \(globalNumber)"
		}
		// A message type without text: the profile name, for example "FileCreatorMessage".
		return garminMessage.profileName + "Message"
	}

	/// All field values of the message as one line of text.
	///
	/// The text is made one time, when the timeline needs it.
	public private(set) lazy var summary: String = {
		nameValues
			.map { "\($0.name):\($0.value)" + ($0.unit ?? "") }
			.joined(separator: " ")
	}()

	/// True when the message type has a field list (`nameValues`).
	///
	/// A message always has a field list. A message type without typed message text uses the profile fields.
	public var hasNameValues: Bool {
		true
	}

	/// The name, value and unit of each field, in display order.
	public var nameValues: [NameValueUnitType] {
		if let display {
			return display.nameValues
		}
		if kind == .unknown {
			return unknownNameValues
		}
		return garminMessage.profileNameValues
	}

	/// The raw fields of an unknown message: the number when the field holds one number, or the bytes as hex.
	private var unknownNameValues: [NameValueUnitType] {
		fieldNumbers.map { fieldNumber in
			let value: String
			if let number = rawNumericValue(for: fieldNumber) {
				value = number == number.rounded() ? String(Int64(number)) : String(number)
			} else {
				let bytes = rawData(for: fieldNumber) ?? Data()
				value = "0x" + bytes.map { byte in
					let hex = String(byte, radix: 16, uppercase: true)
					return hex.count == 1 ? "0" + hex : hex
				}.joined()
			}
			return NameValueUnitType(name: "f\(fieldNumber)", value: value)
		}
	}

	/// The `nameValues` names, each with a comma after it. For CSV export.
	public var namesCommaSeparated: String {
		nameValues.map { $0.name + "," }.joined()
	}

	/// The `nameValues` values, each with a comma after it. For CSV export.
	public var valuesCommaSeparated: String {
		nameValues.map { $0.value + "," }.joined()
	}

	/// The developer field values as one line of text.
	public var devDataFields: String {
		var text = ""
		for developerValue in developerValues {
			if let name = developerValue.fieldName, let value = developerValue.value {
				text += "\(name):\(value)" + (developerValue.units ?? "") + " "
			}
		}
		return text
	}

	/// True when the message has valid data.
	public var isValid: Bool {
		display?.specificMessageIsValid() ?? true
	}

	/// Why the message is not valid. Empty for a valid message.
	public var invalidReason: String {
		display?.specificInvalidReason ?? ""
	}

	// MARK: - Raw fields

	/// The field numbers of the message, in the order of the definition message.
	public var fieldNumbers: [UInt8] {
		garminMessage.fieldNumbers
	}

	/// The stored bytes of a field, in the byte order of the message.
	public func rawData(for fieldNumber: UInt8) -> Data? {
		garminMessage.rawData(for: fieldNumber)
	}

	/// The stored value of a numeric field, with no scale and no offset.
	public func rawNumericValue(for fieldNumber: UInt8) -> Double? {
		garminMessage.rawNumericValue(for: fieldNumber)
	}

	/// The decoded developer field values.
	public var developerValues: [AGFitDeveloperValue] {
		garminMessage.developerValues
	}
}
