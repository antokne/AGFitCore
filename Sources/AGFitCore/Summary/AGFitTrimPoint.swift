//
//  AGFitTrimPoint.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 2/12/26.
//

import Foundation

/// One Record (20) as a possible trim point, for example for a map or a slider.
public struct AGFitTrimPoint: Equatable, Sendable {

	/// The index of the Record in all messages. Use it as `keepStart` or `keepEnd` of a trim.
	public let messageIndex: Int

	/// The seconds from the first Record, with pauses.
	public let elapsed: TimeInterval

	/// The Record distance in meters, if any.
	public let distance: Double?

	/// The latitude in degrees, if the Record has a position.
	public let latitude: Double?

	/// The longitude in degrees, if the Record has a position.
	public let longitude: Double?

	public init(messageIndex: Int, elapsed: TimeInterval, distance: Double?, latitude: Double?, longitude: Double?) {
		self.messageIndex = messageIndex
		self.elapsed = elapsed
		self.distance = distance
		self.latitude = latitude
		self.longitude = longitude
	}

	/// True when the Record has a latitude and a longitude.
	public var hasPosition: Bool {
		latitude != nil && longitude != nil
	}
}
