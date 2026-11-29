//
//  AGRawFitViewModel.swift
//  FitViewer
//
//  Created by Ant Gardiner on 3/08/18.
//  Copyright © 2018 Antokne. All rights reserved.
//

import Foundation
import FitDataProtocol

public class AGRawFitViewModel: NSObject {

	/// All messages of the file, in file order, without a filter.
	private(set) public var allFitMessages: [AGFitMessage] = []

	/// The fork messages that back `allFitMessages`.
	var fitMessages: [FitMessage] {
		allFitMessages.fitMessages
	}

	/// The developer field descriptions of the file. A save needs them to write developer data.
	var fieldDescriptions: [FieldDescriptionMessage] = []

	/// True after a conversion changed the messages. The original file does not change.
	private(set) public var hasConvertedChanges = false

	public func handleFitMessage(message: AGFitMessage) {
		allFitMessages.append(message)
	}

	/// Keeps the developer field descriptions of the file that `reader` read, so that a save can write the developer data.
	public func keepFieldDescriptions(of reader: AGFitReader) {
		fieldDescriptions = reader.fieldDescriptions
	}

	// MARK: - Paused Record conversion

	/// The FTP from the first Session message (threshold power, field 45), if the file has one.
	public var sessionThresholdPower: Double? {
		fitMessages.lazy.compactMap { ($0 as? SessionMessage)?.thresholdPower?.converted(to: .watts).value }.first
	}

	/// The profile from the User Profile message, if the file has one with age, weight and gender.
	public var fileProfile: AGFitProfile? {
		fitMessages.lazy.compactMap { $0 as? UserProfileMessage }.compactMap { AGFitProfile(userProfile: $0) }.first
	}

	/// Checks that the selected rows of the unfiltered table are one block of Paused Records.
	///
	/// - Parameter rows: The selected rows. They must be rows of `allFitMessages` (no filter).
	/// - Returns: The indices of the selected Paused Records, or the reason why the selection is not valid.
	public func validatePausedRecordSelection(rows: IndexSet) -> Result<[Int], AGFitPausedRecordSelectionError> {
		AGFitPausedRecordConverter().validate(messages: fitMessages, selection: rows)
	}

	/// Converts the selected Paused Records to Records, then rebuilds the Lap, Session and Activity messages.
	///
	/// After a successful conversion, `allFitMessages` holds the new messages,
	/// and `hasConvertedChanges` is true. The original file does not change.
	///
	/// - Parameters:
	///   - rows: The selected rows of the unfiltered table.
	///   - profile: Age, weight and sex for calories. Nil uses the User Profile message of the file, if any.
	///   - ftp: FTP in watts for IF and TSS. Nil uses the Session threshold power, if any.
	/// - Returns: The conversion, or the reason why the selection is not valid.
	public func convertPausedRecords(rows: IndexSet, profile: AGFitProfile?, ftp: Double?) -> Result<AGFitPausedRecordConversion, AGFitPausedRecordSelectionError> {
		let result = AGFitPausedRecordConverter().convert(messages: fitMessages, selection: rows)
		if case .success(let conversion) = result {
			let rebuild = AGFitSummaryRebuilder(profile: profile, ftp: ftp).rebuild(messages: conversion.messages)
			allFitMessages = rebuild.messages.map(AGFitMessage.init)
			hasConvertedChanges = true
		}
		return result
	}

	/// Writes all messages to a new file.
	///
	/// - Parameter url: The file to write. Do not use the URL of the open file.
	/// - Returns: nil, or the error.
	public func write(to url: URL) -> AGFitWriterError? {
		AGFitWriter(fileURL: url).write(messages: fitMessages, fieldDescriptions: fieldDescriptions)
	}
	
	public func filterInvalidMessages() -> [AGFitMessage] {
		allFitMessages.filter(\.isValid)
	}
	
	lazy var recordMessages: [RecordMessage] = {
		fitMessages.compactMap {
			guard let recordMessage = $0 as? RecordMessage else {
				return nil
			}
			return recordMessage
		}
	}()
	
}


extension AGRawFitViewModel {
	
	public var radarAnnotations: [AGFitRadarAnnotation] {
		return recordMessages.compactMap {
			$0.hasRadarValues ? AGFitRadarAnnotation(recordMessage: $0) : nil
		}
	}
	
	public var radarPolygons: [AGFitRadarPolygon] {

		var overlays: [AGFitRadarPolygon] = []
		
		var current = AGFitRadarPolygon()
			
		for rawMessage in recordMessages {
			if rawMessage.hasRadarValues {
			
				if current.isPartof(recordMessage: rawMessage) {
					current.addMessage(message: rawMessage)
				}
				else {
					overlays.append(current)
					current = AGFitRadarPolygon()
					current.addMessage(message: rawMessage)
				}
			}
		}
		overlays.append(current)
		return overlays
	}
	
}
