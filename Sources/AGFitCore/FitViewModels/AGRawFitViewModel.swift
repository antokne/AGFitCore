//
//  AGRawFitViewModel.swift
//  FitViewer
//
//  Created by Ant Gardiner on 3/08/18.
//  Copyright © 2018 Antokne. All rights reserved.
//

import Foundation
import FitnessUnits

public class AGRawFitViewModel: NSObject {

	/// All messages of the file, in file order, without a filter.
	private(set) public var allFitMessages: [AGFitMessage] = []

	/// The developer field descriptions of the file. A save needs them to write developer data.
	var fieldDescriptions: [AGFitFieldDescription] = []

	/// True after a conversion or a trim changed the messages. The original file does not change.
	private(set) public var hasEditedChanges = false

	/// The number of conversions and trims. A view that keeps rows from `allFitMessages`
	/// compares it with the value at its last load, and loads the rows again when it changed.
	private(set) public var editCount = 0

	/// The old name of `hasEditedChanges`.
	@available(*, deprecated, renamed: "hasEditedChanges")
	public var hasConvertedChanges: Bool {
		hasEditedChanges
	}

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
		allFitMessages.lazy.compactMap(AGFitSession.init).compactMap { $0.thresholdPower?.converted(to: .watts).value }.first
	}

	/// The profile from the User Profile message, if the file has one with age, weight and gender.
	public var fileProfile: AGFitProfile? {
		allFitMessages.lazy.compactMap(AGFitUserProfile.init).compactMap { AGFitProfile(userProfile: $0) }.first
	}

	/// The FTP in watts from the file: the Session threshold power, else the Wahoo settings (65284, group 0, key 0).
	public var fileFtp: Double? {
		sessionThresholdPower ?? AGFitWahooSettings.ftp(messages: allFitMessages)
	}

	/// The body weight in kilograms from the file: the User Profile weight, else the Wahoo settings
	/// (65284, group 0, key 1). See `AGFitWahooSettings`.
	public var fileWeightKg: Double? {
		allFitMessages.lazy.compactMap(AGFitUserProfile.init).compactMap(\.weightKg).first
			?? AGFitWahooSettings.weightKg(messages: allFitMessages)
	}

	/// Checks that the selected rows of the unfiltered table are one block of Paused Records.
	///
	/// - Parameter rows: The selected rows. They must be rows of `allFitMessages` (no filter).
	/// - Returns: The indices of the selected Paused Records, or the reason why the selection is not valid.
	public func validatePausedRecordSelection(rows: IndexSet) -> Result<[Int], AGFitPausedRecordSelectionError> {
		AGFitPausedRecordConverter().validate(messages: allFitMessages, selection: rows)
	}

	/// Converts the selected Paused Records to Records, then rebuilds the Lap, Session and Activity messages.
	///
	/// After a successful conversion, `allFitMessages` holds the new messages,
	/// and `hasEditedChanges` is true. The original file does not change.
	///
	/// - Parameters:
	///   - rows: The selected rows of the unfiltered table.
	///   - profile: Age, weight and sex for calories. Nil uses the User Profile message of the file, if any.
	///   - ftp: FTP in watts for IF and TSS. Nil uses the Session threshold power, if any.
	/// - Returns: The conversion, or the reason why the selection is not valid.
	public func convertPausedRecords(rows: IndexSet, profile: AGFitProfile?, ftp: Double?) -> Result<AGFitPausedRecordConversion, AGFitPausedRecordSelectionError> {
		// Make the baseline before the conversion. See `AGFitSummaryBaseline`.
		let baseline = AGFitSummaryBaseline(messages: allFitMessages, edit: .conversion)
		let result = AGFitPausedRecordConverter().convert(messages: allFitMessages, selection: rows)
		if case .success(let conversion) = result {
			let rebuilder = AGFitSummaryRebuilder(profile: profile, ftp: ftp)
			let rebuild = rebuilder.rebuild(messages: conversion.messages, baseline: baseline)
			allFitMessages = rebuild.messages
			hasEditedChanges = true
			editCount += 1
		}
		return result
	}

	// MARK: - Discard edits

	/// Discards all conversions and trims: it reads the messages of the file again.
	///
	/// A conversion and a trim change some messages in place, so a copy of the old message list
	/// is not enough to undo them. After this, `hasEditedChanges` is false and `editCount` goes up,
	/// so a view that keeps rows loads them again.
	///
	/// - Parameter url: The original file. Use the URL of the open document.
	/// - Returns: False when the file has no messages. The messages do not change then.
	@discardableResult
	public func discardEdits(reloadingFrom url: URL) -> Bool {
		let reader = AGFitReader(fileUrl: url, keepsUnknownMessages: true)
		reader.read()
		guard reader.messages.isEmpty == false else {
			return false
		}
		allFitMessages = reader.messages
		keepFieldDescriptions(of: reader)
		hasEditedChanges = false
		editCount += 1
		return true
	}

	// MARK: - Trim

	/// Checks the trim points. See `AGFitTrimmer.validate(messages:keepStart:keepEnd:)`.
	///
	/// - Parameters:
	///   - keepStart: The index in `allFitMessages` of the first Record to keep. Nil keeps from the first Record.
	///   - keepEnd: The index in `allFitMessages` of the last Record to keep. Nil keeps to the last Record.
	public func validateTrim(keepStart: Int?, keepEnd: Int?) -> Result<ClosedRange<Int>, AGFitTrimSelectionError> {
		AGFitTrimmer().validate(messages: allFitMessages, keepStart: keepStart, keepEnd: keepEnd)
	}

	/// One trim point for each Record, in file order. See `AGFitTrimmer.trimPoints(in:)`.
	public var trimPoints: [AGFitTrimPoint] {
		AGFitTrimmer().trimPoints(in: allFitMessages)
	}

	/// What a trim with these trim points deletes and adds. The messages do not change.
	///
	/// - Parameters:
	///   - keepStart: The index in `allFitMessages` of the first Record to keep. Nil keeps from the first Record.
	///   - keepEnd: The index in `allFitMessages` of the last Record to keep. Nil keeps to the last Record.
	public func trimPreview(keepStart: Int?, keepEnd: Int?) -> Result<AGFitTrimSummary, AGFitTrimSelectionError> {
		AGFitTrimmer().preview(messages: allFitMessages, keepStart: keepStart, keepEnd: keepEnd)
	}

	/// Deletes the start or the end of the activity, then rebuilds the Lap, Session and Activity messages.
	///
	/// The rebuild recalculates the maximum fields, so a maximum can go down.
	/// After a successful trim, `allFitMessages` holds the new messages,
	/// and `hasEditedChanges` is true. The original file does not change.
	///
	/// - Parameters:
	///   - keepStart: The index in `allFitMessages` of the first Record to keep. Nil keeps from the first Record.
	///   - keepEnd: The index in `allFitMessages` of the last Record to keep. Nil keeps to the last Record.
	///   - profile: Age, weight and sex for calories. Nil uses the User Profile message of the file, if any.
	///   - ftp: FTP in watts for IF and TSS. Nil uses the Session threshold power, if any.
	/// - Returns: The trim, or the reason why the trim is not possible.
	public func trim(
		keepStart: Int?,
		keepEnd: Int?,
		profile: AGFitProfile?,
		ftp: Double?
	) -> Result<AGFitTrim, AGFitTrimSelectionError> {
		// Make the baseline before the trim: the trim changes the Lap and Session times in place.
		let baseline = AGFitSummaryBaseline(messages: allFitMessages, edit: .trim)
		let result = AGFitTrimmer().trim(messages: allFitMessages, keepStart: keepStart, keepEnd: keepEnd)
		if case .success(let trim) = result {
			let rebuilder = AGFitSummaryRebuilder(profile: profile, ftp: ftp, maximumRule: .recalculate)
			let rebuild = rebuilder.rebuild(messages: trim.messages, baseline: baseline)
			allFitMessages = rebuild.messages
			hasEditedChanges = true
			editCount += 1
		}
		return result
	}

	/// Writes all messages to a new file.
	///
	/// - Parameter url: The file to write. Do not use the URL of the open file.
	/// - Returns: nil, or the error.
	public func write(to url: URL) -> AGFitWriterError? {
		AGFitWriter(fileURL: url).write(messages: allFitMessages, fieldDescriptions: fieldDescriptions)
	}
	
	public func filterInvalidMessages() -> [AGFitMessage] {
		allFitMessages.filter(\.isValid)
	}
	
	/// The Records and Paused Records of the file.
	lazy var recordMessages: [AGFitRecord] = {
		allFitMessages.compactMap(AGFitRecord.init)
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
