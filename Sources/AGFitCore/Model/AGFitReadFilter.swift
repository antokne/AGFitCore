//
//  AGFitReadFilter.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol

/// The messages that a read keeps.
public enum AGFitReadFilter: Sendable {
	/// All messages, with Paused Records.
	case all
	/// Session, Lap and Device Info messages only.
	case summary
	/// Record messages only.
	case records

	/// The fork message types for the filter.
	var messageTypes: [FitMessage.Type] {
		switch self {
		case .all:
			var types = FitFileDecoder.defaultMessages
			types.append(PausedMessage.self)
			return types
		case .summary:
			return [SessionMessage.self, LapMessage.self, DeviceInfoMessage.self]
		case .records:
			return [RecordMessage.self]
		}
	}
}
