//
//  AGFitTrimmer+Points.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 2/12/26.
//

import Foundation

extension AGFitTrimmer {

	/// One trim point for each Record (20) that has a timestamp, in file order.
	public func trimPoints(in messages: [AGFitMessage]) -> [AGFitTrimPoint] {
		var origin: Date?
		return messages.enumerated().compactMap { index, message in
			guard message.kind == .record, let record = AGFitRecord(message), let date = record.timestamp else {
				return nil
			}
			let start = origin ?? date
			origin = start
			return AGFitTrimPoint(messageIndex: index,
								  elapsed: date.timeIntervalSince(start),
								  distance: record.distance?.converted(to: .meters).value,
								  latitude: record.latitude?.converted(to: .degrees).value,
								  longitude: record.longitude?.converted(to: .degrees).value)
		}
	}
}
