//
//  AGFitBaseType.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol

/// The FIT base type of a developer field, for example `sint16`.
public enum AGFitBaseType: UInt8, Sendable {
	case enumType = 0
	case sint8 = 1
	case uint8 = 2
	case sint16 = 3
	case uint16 = 4
	case sint32 = 5
	case uint32 = 6
	case string = 7
	case float32 = 8
	case float64 = 9

	/// The fork value. The two types have the same raw values.
	var baseType: BaseType {
		BaseType(rawValue: rawValue) ?? .uint8
	}
}
