//
//  AGFitManufacturer.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import AntMessageProtocol

/// The manufacturer of a device: the FIT `manufacturer` value and its name.
public struct AGFitManufacturer: Hashable, Sendable {
	/// The FIT `manufacturer` value, for example 32 for Wahoo Fitness.
	public let id: UInt16
	public let name: String

	public init(id: UInt16, name: String) {
		self.id = id
		self.name = name
	}

	/// The value for the fork.
	var manufacturer: Manufacturer {
		Manufacturer(id: id, name: name)
	}
}
