//
//  AGFitPowerMetricsCalculator.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 28/11/26.
//

import Foundation
import FitDataProtocol

/// Calculates training values from a list of records.
///
/// The NP, IF, TSS and VI formulas come from TrainingPeaks and Dr. Andy Coggan, as given on
/// https://fitliferegime.com/tools/fitness-assessment/cycling-np-if-calculator
///
/// The calculator expects records at 1 Hz. Each record counts as one second.
/// Head units can treat pauses and dropouts in a different way, so their values can be different from these values.
public struct AGFitPowerMetricsCalculator {

	/// The rolling window for Normalized Power, in samples (seconds at 1 Hz).
	public static let normalizedPowerWindow = 30

	public init() {}

	// MARK: - Normalized Power

	/// Normalized Power.
	///
	/// 1. Calculate the 30 s rolling average of power. The first value is the average of the first 30 samples.
	/// 2. Raise each rolling average to the 4th power.
	/// 3. Calculate the mean of these values.
	/// 4. NP is the 4th root of the mean.
	///
	/// A record without power counts as 0 W.
	///
	/// - Parameter records: The records, in time order, at 1 Hz.
	/// - Returns: NP in watts. Nil if there are fewer than 30 records, or no record has power.
	public func normalizedPower(records: [RecordMessage]) -> Double? {
		guard records.contains(where: { $0.power != nil }) else {
			return nil
		}
		return normalizedPower(powers: records.map { $0.power?.converted(to: .watts).value ?? 0 })
	}

	/// Normalized Power from 1 Hz power samples. See `normalizedPower(records:)`.
	public func normalizedPower(powers: [Double]) -> Double? {
		let window = Self.normalizedPowerWindow
		guard powers.count >= window else {
			return nil
		}
		var windowSum = powers[0..<window].reduce(0, +)
		var sumOfFourthPowers = pow(windowSum / Double(window), 4)
		var count = 1.0
		for index in window..<powers.count {
			windowSum += powers[index] - powers[index - window]
			sumOfFourthPowers += pow(windowSum / Double(window), 4)
			count += 1
		}
		return pow(sumOfFourthPowers / count, 0.25)
	}

	// MARK: - IF, TSS, VI

	/// Intensity Factor: IF = NP / FTP.
	public func intensityFactor(normalizedPower: Double, ftp: Double) -> Double? {
		guard ftp > 0 else { return nil }
		return normalizedPower / ftp
	}

	/// Training Stress Score: TSS = (seconds × NP × IF) / (FTP × 3,600) × 100.
	///
	/// - Parameters:
	///   - normalizedPower: NP in watts.
	///   - intensityFactor: IF.
	///   - duration: The duration in seconds (the timer time).
	///   - ftp: FTP in watts.
	public func trainingStressScore(normalizedPower: Double, intensityFactor: Double, duration: TimeInterval, ftp: Double) -> Double? {
		guard ftp > 0 else { return nil }
		return (duration * normalizedPower * intensityFactor) / (ftp * 3_600) * 100
	}

	/// Variability Index: VI = NP / average power.
	public func variabilityIndex(normalizedPower: Double, averagePower: Double) -> Double? {
		guard averagePower > 0 else { return nil }
		return normalizedPower / averagePower
	}

	// MARK: - Work and calories

	/// Total work in joules: the sum of power (W) × 1 s for each record.
	///
	/// - Parameter records: The records at 1 Hz.
	/// - Returns: Work in joules. Nil if no record has power.
	public func totalWork(records: [RecordMessage]) -> Double? {
		let powers = records.compactMap { $0.power?.converted(to: .watts).value }
		guard powers.isEmpty == false else { return nil }
		return powers.reduce(0, +)
	}

	/// Calories from heart rate, with the Keytel et al. (2005) formula without VO2max.
	///
	/// - Male: kcal/min = (−55.0969 + 0.6309 × HR + 0.1988 × weight kg + 0.2017 × age) / 4.184
	/// - Female: kcal/min = (−20.4022 + 0.4472 × HR − 0.1263 × weight kg + 0.074 × age) / 4.184
	///
	/// Each record with heart rate adds kcal/min × 1/60 min. A negative value counts as 0.
	/// The constants were written from memory of the published paper. Check them against the paper.
	///
	/// - Parameters:
	///   - records: The records at 1 Hz.
	///   - profile: Age, weight and sex. Nil gives a nil result.
	/// - Returns: Calories in kcal. Nil if there is no profile, or no record has heart rate.
	public func calories(records: [RecordMessage], profile: AGFitProfile?) -> Double? {
		guard let profile else { return nil }
		let heartRates = records.compactMap { $0.heartRate?.value }
		guard heartRates.isEmpty == false else { return nil }
		return heartRates.reduce(0) { total, heartRate in
			total + max(0, Self.keytelCaloriesPerMinute(heartRate: heartRate, profile: profile)) / 60
		}
	}

	/// Keytel et al. (2005) calories per minute, without VO2max.
	static func keytelCaloriesPerMinute(heartRate: Double, profile: AGFitProfile) -> Double {
		switch profile.sex {
		case .male:
			return (-55.0969 + 0.6309 * heartRate + 0.1988 * profile.weightKg + 0.2017 * profile.age) / 4.184
		case .female:
			return (-20.4022 + 0.4472 * heartRate - 0.1263 * profile.weightKg + 0.074 * profile.age) / 4.184
		}
	}

	// MARK: - Ascent and descent

	/// Total ascent and descent from the record altitudes.
	///
	/// The function adds each change of altitude between two records with altitude. It does not smooth the data.
	///
	/// - Parameter records: The records, in time order.
	/// - Returns: Ascent and descent in meters (both positive). Nil if fewer than two records have altitude.
	public func ascentAndDescent(records: [RecordMessage]) -> (ascent: Double, descent: Double)? {
		let altitudes = records.compactMap { $0.altitude?.converted(to: .meters).value }
		guard altitudes.count >= 2 else { return nil }
		var ascent = 0.0
		var descent = 0.0
		for (previous, next) in zip(altitudes, altitudes.dropFirst()) {
			let change = next - previous
			if change > 0 {
				ascent += change
			} else {
				descent -= change
			}
		}
		return (ascent, descent)
	}
}
