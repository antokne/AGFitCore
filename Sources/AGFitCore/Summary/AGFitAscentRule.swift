//
//  AGFitAscentRule.swift
//  AGFitCore
//
//  Created by Antony Gardiner on 3/12/26.
//

import Foundation

/// The rules for total_ascent and total_descent of each Lap (21, 22) and each Session (22, 23) after an edit.
///
/// This file holds all the ascent and descent rules of the summary rebuild. `AGFitSummaryRebuilder` calls it
/// and does not calculate ascent or descent in a different place. The plan is in
/// `fit-viewer-mac/docs/summary-rebuild-fields-plan.md`, section "Ascent and descent rules".
///
/// ## Why
///
/// The device calculates ascent with its own altitude threshold and smoothing. The rebuild cannot do the same
/// calculation. With no change to the Records, the rebuild gives a different value (Garmin 663 m → 633 m,
/// Wahoo 160 m → 158 m). Thus the rebuild keeps the device value and changes only the part that the edit changes.
///
/// ## The rule
///
/// For each Lap and each Session, and for ascent and descent separately:
///
///     new value = original value + (calculated after − calculated before)
///
/// - calculated before: `AGFitPowerMetricsCalculator.ascentAndDescent` for the Records of this Lap or Session
///   before the edit.
/// - calculated after: the same function for the Records of this Lap or Session after the edit.
/// - Both values use the same threshold. Thus the difference shows only the effect of the edit.
///
/// ## Cases
///
/// | Case | Result |
/// |---|---|
/// | The edit does not change the Records of this Lap or Session. | The original value, with no change. |
/// | Conversion: Paused Records become Records in this Lap or Session. | The original value + the converted climb. |
/// | Trim: Records are cut from this Lap or Session. | The original value − the climb of the cut part. |
/// | The trim cuts all Records of this Lap or Session. | The trimmer removes the message. No value. |
/// | The result is less than 0. | 0. |
/// | The original message has no ascent field. | The rebuild does not add the field. |
/// | The Records have no altitude, and the edit changes the Records. | The rebuild removes the field and flags it. |
/// | The Records have no altitude, and the edit does not change the Records. | The original value, with no change. |
///
/// ## Wahoo ascent and descent developer fields
///
/// Wahoo Records can have the developer fields `ascent` (12:0) and `descent` (0:4): the total ascent and descent
/// in meters from the start of the activity. A Paused Record has the same value as the last Record before the pause.
///
/// 1. Use these fields only if the file has them. Else use the rule above.
/// 2. Use these fields only if the last Record value is the same as the original Session total (the sum of all
///    Sessions). Else a different tool possibly changed the file. Then use the rule above.
/// 3. Trim: for each Lap and Session that the trim changes, the new value = the field value at the last kept
///    Record − the field value at the first kept Record. If the kept part has no Record with the field,
///    use the rule above.
/// 4. Conversion: the field values do not change through the Paused Records, so they cannot give the climb of the
///    converted part. Use the rule above.
/// 5. The rebuild does not change these fields in any Record or Paused Record.
///
/// After a conversion, the last Record value is less than the new Session total_ascent. Thus rule 2 stops the use
/// of these fields for a later trim of the same file.
public enum AGFitAscentRule {

	/// Ascent or descent.
	public enum Direction: Sendable {
		case ascent
		case descent

		/// The name of the Wahoo developer field in the Records.
		var developerFieldName: String {
			switch self {
			case .ascent: "ascent"
			case .descent: "descent"
			}
		}
	}

	/// How the rule set the new value.
	public enum Method: Equatable, Sendable {
		/// The edit did not change the Records. The value is the original value.
		case unchanged
		/// original + (calculated after − calculated before).
		case calculatedChange(before: Double, after: Double)
		/// The Wahoo developer field: the value at the last kept Record − the value at the first kept Record.
		case wahooDeveloperField
	}

	/// The result of the rule for one field.
	enum Outcome: Equatable {
		/// The original message has no such field. The rebuild does not add it.
		case absent
		/// The rebuild writes `value`.
		case value(Double, original: Double, method: Method)
		/// The Records have no altitude and the edit changed them. The rebuild removes the field and flags it.
		case removed
	}

	/// Two Wahoo developer values are the same when they are less than this apart, in meters.
	/// total_ascent is a whole number of meters.
	static let developerFieldTolerance = 0.5

	/// The Records of one Lap or Session before and after the edit.
	struct Records {
		/// The Records before the edit.
		let before: [AGFitRecord]
		/// The Records after the edit.
		let after: [AGFitRecord]
	}

	/// The new value of total_ascent or total_descent for one Lap or Session.
	///
	/// - Parameters:
	///   - direction: Ascent or descent.
	///   - original: The value in the original message, in meters. Nil when the message has no such field.
	///   - records: The Records of this Lap or Session before and after the edit.
	///   - usesWahooTrimRule: True for a trim when the baseline found that the Wahoo developer field is usable
	///     (rule 2). Then rule 3 applies.
	///   - threshold: The altitude threshold for `AGFitPowerMetricsCalculator.ascentAndDescent`.
	static func outcome(
		direction: Direction,
		original: Double?,
		records: Records,
		usesWahooTrimRule: Bool,
		threshold: Double
	) -> Outcome {
		guard let original else {
			return .absent
		}
		let before = records.before
		let after = records.after
		guard recordsChanged(before: before, after: after) else {
			return .value(original, original: original, method: .unchanged)
		}

		if usesWahooTrimRule,
		   let value = developerFieldChange(records: after, name: direction.developerFieldName) {
			return .value(max(0, value), original: original, method: .wahooDeveloperField)
		}

		let calculator = AGFitPowerMetricsCalculator()
		guard let calculatedBefore = calculator.ascentAndDescent(records: before, threshold: threshold),
			  let calculatedAfter = calculator.ascentAndDescent(records: after, threshold: threshold) else {
			return .removed
		}
		let beforeValue = direction == .ascent ? calculatedBefore.ascent : calculatedBefore.descent
		let afterValue = direction == .ascent ? calculatedAfter.ascent : calculatedAfter.descent
		return .value(max(0, original + afterValue - beforeValue),
					  original: original,
					  method: .calculatedChange(before: beforeValue, after: afterValue))
	}

	/// True when the edit changed the Records: a different number of Records, or a different first or last time.
	static func recordsChanged(before: [AGFitRecord], after: [AGFitRecord]) -> Bool {
		before.count != after.count
			|| before.first?.timestamp != after.first?.timestamp
			|| before.last?.timestamp != after.last?.timestamp
	}

	/// The developer field value at the last Record that has it − the value at the first Record that has it.
	/// Nil when no Record has the field.
	static func developerFieldChange(records: [AGFitRecord], name: String) -> Double? {
		guard let first = records.lazy.compactMap({ $0.developerNumber(named: name) }).first,
			  let last = records.reversed().lazy.compactMap({ $0.developerNumber(named: name) }).first else {
			return nil
		}
		return last - first
	}

	/// Rule 1 and rule 2: true when the Records have the developer field, and the last value is the same as the
	/// Session total.
	///
	/// - Parameters:
	///   - records: All Records of the file before the edit, in file order.
	///   - name: The developer field name.
	///   - sessionTotal: The sum of the Session total_ascent (or total_descent) values. Nil when no Session has it.
	static func developerFieldMatches<S: BidirectionalCollection>(
		records: S,
		name: String,
		sessionTotal: Double?
	) -> Bool where S.Element == AGFitRecord {
		guard let sessionTotal,
			  let last = records.reversed().lazy.compactMap({ $0.developerNumber(named: name) }).first else {
			return false
		}
		return abs(last - sessionTotal) < developerFieldTolerance
	}
}
