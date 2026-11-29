//
//  AGFitMessageNumber.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation

/// Global message numbers of the FIT profile that the app uses.
public enum AGFitMessageNumber {
	public static let fileId: UInt16 = 0
	public static let session: UInt16 = 18
	public static let lap: UInt16 = 19
	public static let record: UInt16 = 20
	public static let event: UInt16 = 21
	public static let deviceInfo: UInt16 = 23
	public static let activity: UInt16 = 34
	public static let fieldDescription: UInt16 = 206
	public static let developerDataId: UInt16 = 207
	/// The Paused Record. It is not in the FIT profile. It has the Record layout.
	public static let pausedRecord: UInt16 = 65280
}
