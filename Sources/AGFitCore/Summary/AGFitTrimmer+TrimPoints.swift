//
//  AGFitTrimmer+TrimPoints.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 2/12/26.
//

import Foundation

/// Trim points from a chart range. The chart x axis is the time from the first Record, or the Record distance.
extension AGFitTrimmer {

	/// The first Record at or after `seconds` from the first Record, or nil.
	public func firstRecordIndex(in messages: [AGFitMessage], atOrAfterElapsed seconds: TimeInterval) -> Int? {
		guard let origin = firstRecordDate(in: messages) else { return nil }
		return messages.indices.first { elapsed(messages[$0], since: origin).map { $0 >= seconds } ?? false }
	}

	/// The last Record at or before `seconds` from the first Record, or nil.
	public func lastRecordIndex(in messages: [AGFitMessage], atOrBeforeElapsed seconds: TimeInterval) -> Int? {
		guard let origin = firstRecordDate(in: messages) else { return nil }
		return messages.indices.last { elapsed(messages[$0], since: origin).map { $0 <= seconds } ?? false }
	}

	/// The first Record with a distance at or after `meters`, or nil.
	public func firstRecordIndex(in messages: [AGFitMessage], atOrAfterDistance meters: Double) -> Int? {
		messages.indices.first { distance(messages[$0]).map { $0 >= meters } ?? false }
	}

	/// The last Record with a distance at or before `meters`, or nil.
	public func lastRecordIndex(in messages: [AGFitMessage], atOrBeforeDistance meters: Double) -> Int? {
		messages.indices.last { distance(messages[$0]).map { $0 <= meters } ?? false }
	}

	private func firstRecordDate(in messages: [AGFitMessage]) -> Date? {
		messages.lazy.filter { $0.kind == .record }.compactMap { AGFitRecord($0)?.timestamp }.first
	}

	/// The seconds from `origin` to a Record. Nil for other messages.
	private func elapsed(_ message: AGFitMessage, since origin: Date) -> TimeInterval? {
		guard message.kind == .record, let date = AGFitRecord(message)?.timestamp else { return nil }
		return date.timeIntervalSince(origin)
	}

	/// The distance of a Record in meters. Nil for other messages.
	private func distance(_ message: AGFitMessage) -> Double? {
		guard message.kind == .record else { return nil }
		return AGFitRecord(message)?.distance?.converted(to: .meters).value
	}
}
