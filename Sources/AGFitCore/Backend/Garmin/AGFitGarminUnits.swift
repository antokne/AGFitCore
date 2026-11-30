//
//  AGFitGarminUnits.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 30/11/26.
//

import Foundation
import FitnessUnits

/// Maps the units of the Garmin FIT profile to Foundation units.
///
/// The Garmin SDK gives each field value as a plain number, with the units of the profile as text
/// (for example "m/s"). The typed messages give `Measurement` values. This is the one table that
/// changes the profile units to `Unit` values. The tests check it.
enum AGFitGarminUnits {

	/// The profile units for an angle that the profile stores as semicircles.
	static let semicircles = "semicircles"

	/// Degrees in one semicircle: 180 / 2^31.
	static let degreesPerSemicircle = 180.0 / 2_147_483_648.0

	/// The Foundation unit for the profile units, or nil when the table does not have the units.
	///
	/// For "semicircles" the result is degrees. Change the value with `degreesPerSemicircle` first.
	static func unit(for profileUnits: String) -> Unit? {
		table[profileUnits]
	}

	/// The value in `unit(for:)`. It changes semicircles to degrees. Other values do not change.
	static func value(_ value: Double, profileUnits: String) -> Double {
		profileUnits == semicircles ? value * degreesPerSemicircle : value
	}

	/// The unit of a training stress score (TSS). The profile units are "tss".
	static let trainingStress = UnitCount(symbol: "tss")

	/// The unit of an intensity factor (IF). The profile has no units for it.
	static let intensityFactor = UnitCount(symbol: "if")

	private static let table: [String: Unit] = [
		"s": UnitDuration.seconds,
		"seconds": UnitDuration.seconds,
		"ms": UnitDuration.milliseconds,
		"min": UnitDuration.minutes,
		"minutes": UnitDuration.minutes,
		"m": UnitLength.meters,
		"mm": UnitLength.millimeters,
		"km": UnitLength.kilometers,
		"m/s": UnitSpeed.metersPerSecond,
		"mps": UnitSpeed.metersPerSecond,
		"semicircles": UnitAngle.degrees,
		"degrees": UnitAngle.degrees,
		"radians": UnitAngle.radians,
		"watts": UnitPower.watts,
		"bpm": UnitCadence.beatsPerMinute,
		"rpm": UnitCadence.revolutionsPerMinute,
		"strides/min": UnitCadence.stridesPerMinute,
		"strokes/min": UnitCadence.strokesPerMinute,
		"%": UnitPercent.percent,
		"percent": UnitPercent.percent,
		"C": UnitTemperature.celsius,
		"kcal": UnitEnergy.kilocalories,
		"calories": UnitEnergy.calories,
		"J": UnitEnergy.joules,
		"V": UnitElectricPotentialDifference.volts,
		"kg": UnitMass.kilograms,
		"g": UnitMass.grams,
		"Pa": UnitPressure.newtonsPerMetersSquared,
		"bar": UnitPressure.bars,
		"mmHg": UnitPressure.millimetersOfMercury,
		"counts": UnitCount.counts,
		"cycles": UnitCount.cycles,
		"strokes": UnitCount.strokes,
		"lengths": UnitCount.lengths,
		"steps": UnitCount.steps,
		"tss": trainingStress,
	]
}
