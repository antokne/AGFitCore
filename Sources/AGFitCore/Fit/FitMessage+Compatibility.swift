//
//  FitMessage+Compatibility.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitDataProtocol

/// The part of the old `FitMessage` text API that other packages still use.
///
/// AGFitnessData logs `DeviceInfoMessage.name`. The migration removes this extension with `FitDataProtocol` (Phase 5).
extension FitMessage {

	/// The display name of the message type, for example "DeviceInfo". The same text as `AGFitMessage.name`.
	@available(*, deprecated, message: "Use AGFitMessage.name. FitDataProtocol will be removed.")
	public var name: String {
		AGFitMessage(self).name
	}
}
