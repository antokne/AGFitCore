//
//  AGFitEnumValue.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation

/// A FIT enum value and its display name, for example sport 2 "Cycling".
///
/// The message text uses it. `AGFitGarminNames` gives the name.
struct AGFitEnumValue: Equatable {
	let rawValue: Int
	let name: String

	init(rawValue: Int, name: String = "") {
		self.rawValue = rawValue
		self.name = name
	}
}
