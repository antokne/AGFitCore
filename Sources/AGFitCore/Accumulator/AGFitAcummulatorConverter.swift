//
//  Accumulator.swift
//
//
//  Created by Antony Gardiner on 31/05/23.
//

import Foundation
import AGCore
import AntMessageProtocol

public enum AGFitConverterError: Error {
	case failedToSaveFit
	case invalidStartDate
}

/// Converts raw data into fit messages.
/// Note that this converts accumulated data into a fit file
public class AGFitAccumulatorConverter {

	private let accumulator: AGAccumulator
	private let fitWriter: AGFitWriter
	private let config: AGFitConverterConfig
	
	private var logger = AGLogger(subsystem: "com.antokne.fitcore", category: "AGFitAccumulatorConverter")

	private var fieldDescriptions: [AGFitFieldDescription] = []
    
    /// Converts accumulated data into fit messages
    /// - Parameters:
    ///   - config: config to use during the process
    ///   - accumulator: the accumulated data to convert
    ///   - fitWriter: the fit write to use to write to a file.
	public init(config: AGFitConverterConfig, accumulator: AGAccumulator, fitWriter: AGFitWriter) {
		self.accumulator = accumulator
		self.fitWriter = fitWriter
		self.config = config
	}
	
	// MARK: - convert raw messages into fit messages.
		
	/// Processes all accumulated and raw data and generates fit messages into the the fit writer ready for saving to fit file.
	/// - Returns: Nil or an error
	public func convertToFitMessages() async -> AGFitConverterError? {
			
		let startDateGMT = accumulator.startDate ?? Date()

		logger.info("Started convert to Fit startDateGMT    = \(startDateGMT)")

		// GMT Based start date.
		guard let startDateLocal = Calendar.gmt.dateBySettingTimeFrom(timeZone: TimeZone.current, of: startDateGMT) else {
			logger.error("Failed to generate fit for startDateLocal = \(startDateGMT)")
			return AGFitConverterError.invalidStartDate
		}
		
		logger.info("Started convert to Fit local startDate = \(startDateLocal)")

		// Add a file Id message.
		fitWriter.append(createFileIdMessage(name: config.name, date: startDateGMT).message)
		
		// Add developer fields if they exist.
		if let devData = config.developerData {
			
			// Add developer data id messages
			fitWriter.append(createDeveloperDataIdMessage(devDataIndex: devData.developerDataIndex))
			
			logger.info("Adding \(devData.fields.count) dev data fields.")

			// Add Field description messages
			for devField in devData.fields {
				let fieldDescMessage = createFieldDescriptionMessage(
					name: devField.name,
					developerDataIndex: devData.developerDataIndex,
					fieldDefinitionNumber: devField.fieldDefinitionNumber,
					messageNumber: devField.nativeMessageNum,
					baseUnit: devField.baseUnit)
				fitWriter.append(fieldDescMessage)
				fieldDescriptions.append(fieldDescMessage)
			}
		}

		// Add sport messsage
		fitWriter.append(createSportMessage(sport: config.sport,
											subSport: config.subSport).message)

		// If we have sensor data we could also add device info messages.
		
		// Add a Start Event.
		fitWriter.append(createEventMessage(date: startDateGMT, eventType: .start))
		
		// Loop through all instand data and create record messages
		let lastRecordDate = createRecordMessages(startDate: startDateGMT)
		
		// Add a Stop all Event.
		fitWriter.append(createEventMessage(date: lastRecordDate,
															eventType: .stopAll))
		
		// Add lap message at the end
		fitWriter.append(createLapMessage(date: lastRecordDate,
														  lapData: accumulator.lapData.currentData))

		// Add session message at the end
		fitWriter.append(createSessionMessage(date: lastRecordDate,
															  sessionData: accumulator.sessionData.currentData))

		// activity message at the very end
		fitWriter.append(createActivityMessage(date: lastRecordDate,
															   allSessions: accumulator.sessionData))
		
		logger.info("Completed convert to Fit.")
		return nil
	}
	
	/// Interates over all accumulated raw data and creates a record message at 1Hz.
	/// - Parameter startDate: the activity start date.
	/// - Returns: Last record date.
	internal func createRecordMessages(startDate: Date) -> Date {
	
		var paused = false
		
		var lastRecordDate = startDate
		
		logger.info("Generating \(self.accumulator.rawData.data.keys.count) messages.")
		
		for second in accumulator.rawData.data.keys.sorted() {
			
			let recordDate = startDate.addingTimeInterval(TimeInterval(second))
			
			/// The data for this timestamp or second in the recorded activity
			guard let secondData: AGAccumulatorRawInstantData = accumulator.rawData.data[second] else {
				continue
			}
			
			let arrayData = accumulator.rawData.arrayData[second]
			
			// if not paused and now paused then
			if !paused && secondData.paused {
				// add a pause event
				fitWriter.append(createEventMessage(date: recordDate, eventType: .stop))
			}
			// if paused and now not paused, then
			else if paused && !secondData.paused {
				// add a resume event
				fitWriter.append(createEventMessage(date: recordDate, eventType: .start))
			}
			
			paused = secondData.paused
			
			if !paused {
				// Add record messages
				fitWriter.append(createRecordMessage(date: recordDate,
																	 rawData: secondData,
																	 arrayData: arrayData))
			}
				
			lastRecordDate = recordDate
		}
		return lastRecordDate
	}
	
	// MARK: - Create messages

	internal func createFileIdMessage(name: String? = nil,
									  date: Date = Date(),
									  manufacturerId: Int = 0) -> AGFitFileId {
		// time created -> Now
		// Type 		-> Activity
		// manufacturer -> Default to unknown.
		AGFitFileId(productName: name, creationDate: date, manufacturerId: manufacturerId)
	}

	internal func createFieldDescriptionMessage(name: String,
												developerDataIndex: UInt8,
												fieldDefinitionNumber: UInt8,
												messageNumber: UInt16? = nil,
												units: String? = nil,
												baseUnit: AGFitBaseType) -> AGFitFieldDescription {
		AGFitFieldDescription(name: name,
							  developerDataIndex: developerDataIndex,
							  fieldDefinitionNumber: fieldDefinitionNumber,
							  messageNumber: messageNumber,
							  units: units,
							  baseType: baseUnit)
	}

	internal func createDeveloperDataIdMessage(devDataIndex: UInt8 = 0) -> AGFitDeveloperDataId {
		AGFitDeveloperDataId(dataIndex: devDataIndex)
	}

	internal func createSportMessage(name: String? = nil,
									 sport: AGFitSport,
									 subSport: AGFitSubSport) -> AGFitSportMessage {
		AGFitSportMessage(name: name, sport: sport, subSport: subSport)
	}

	internal func createRecordMessage(date: Date,
									  rawData: AGAccumulatorRawInstantData,
									  arrayData: AGAccumulatorRawArrayInstantData?) -> AGFitMessage {
		let record = AGFitRecord(timestamp: date,
								 latitude: rawData.value(for: .latitude),
								 longitude: rawData.value(for: .longitude),
								 distance: rawData.value(for: .distance),
								 altitude: rawData.value(for: .altitude),
								 speed: rawData.value(for: .speed),
								 gpsAccuracy: rawData.value(for: .verticalAccuracy))
		record.addRadarDeveloperData(fieldDescriptions: fieldDescriptions, rawData: rawData, arrayData: arrayData)
		return record.message
	}

	internal func createEventMessage(date: Date, eventType: AGFitTimerEventType) -> AGFitMessage {
		AGFitEvent.timer(type: eventType, date: date, template: nil).message
	}

	internal func createLapMessage(date: Date, lapData: AGAccumulatorData) -> AGFitMessage {
		summaryFactory.lap(date: date, lapData: lapData).message
	}

	internal func createSessionMessage(date: Date, sessionData: AGAccumulatorData) -> AGFitMessage {
		summaryFactory.session(date: date, sessionData: sessionData, numberOfLaps: 1).message
	}

	internal func createActivityMessage(date: Date, allSessions: AGAccumulatorMultiData) -> AGFitMessage {
		summaryFactory.activity(date: date, totalTimerTime: allSessions.activityTotalTime, numberOfSessions: 1).message
	}

	/// The factory for Lap, Session and Activity messages. It uses the current developer field descriptions.
	private var summaryFactory: AGFitSummaryMessageFactory {
		AGFitSummaryMessageFactory(sport: config.sport, subSport: config.subSport, fieldDescriptions: fieldDescriptions)
	}

	/// Writres all the fit messages to a fit file
	/// - Returns: nil or an error.
	public func write() async -> AGFitConverterError? {
		
		let result = fitWriter.write()
		if result != nil {
			return AGFitConverterError.failedToSaveFit
		}
		
		return nil
	}
	
}

