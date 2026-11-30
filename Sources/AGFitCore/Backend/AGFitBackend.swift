//
//  AGFitBackend.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation

/// The FIT library that decodes a file.
///
/// Phase 3 of the migration plan adds the Garmin FIT SDK for read. The fork stays the default
/// until Phase 4 adds the Garmin write. A message that the Garmin backend decodes is read-only:
/// the Paused Record conversion and the save need a message from the fork.
public enum AGFitBackend: String, CaseIterable, Sendable {
	/// `FitDataProtocol`, the fork.
	case fitDataProtocol
	/// The Garmin FIT Swift SDK (`FITSwiftSDK`).
	case garmin

	/// The environment variable that sets `defaultBackend`, for example `AGFIT_BACKEND=garmin`.
	public static let environmentVariable = "AGFIT_BACKEND"

	/// The backend that `AGFitReader` uses when the caller does not give one.
	///
	/// The value of `AGFIT_BACKEND` sets it at start. Else it is `fitDataProtocol`.
	/// A debug setting in an app can change it before it reads a file.
	nonisolated(unsafe) public static var defaultBackend: AGFitBackend = {
		ProcessInfo.processInfo.environment[environmentVariable].flatMap(AGFitBackend.init(rawValue:)) ?? .fitDataProtocol
	}()

	/// True when messages from this backend support the conversion and the save.
	public var supportsEditing: Bool {
		self == .fitDataProtocol
	}
}
