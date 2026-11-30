# Golden snapshots

These files are the Phase 1 test baseline of the FIT SDK migration. The fork (`FitDataProtocol`) made them. The Garmin SDK backend must give the same files.

- `<fixture>.json`: one fixture file. It has the message counts and order, the timeline text of each message, the summary card values and the chart samples. `AGFitGoldenFileTests` makes it.
- `conversion-<case>.json`: one Paused Record conversion of the ELEMNT ROAM file. `AGFitGoldenConversionTests` makes it.

- `garmin-differences/<fixture>.txt`: the differences between the Garmin backend result and `<fixture>.json`. `AGFitGoldenGarminTests` makes it. It does not include chart sample values that differ only by floating-point noise.
- `garmin-differences/conversion-<case>.txt`: the differences between the Garmin conversion and `conversion-<case>.json`. `AGFitGoldenGarminConversionTests` makes it.

Each array item is on its own line, so `git diff` shows the changed messages.

## Garmin backend differences

Each line in `garmin-differences/` must be one of these:

- A result that is more correct than the fork result. For example, a message that the Garmin profile knows shows its profile fields, and not "Unknown 104" or "Sorry, not implemented yet."
- A permitted difference that the migration plan lists. For example, a speed of 10.45 m/s shows as 10.4, because the fork value is 10.4500001 and the Garmin value is 10.4499999.
- A fork defect that the migration plan lists. For example, the fork does not decode a big-endian `grade`, so a Record shows no grade with the fork and `Grde:-1.3%` with Garmin.

If a change adds a line that is not one of these, fix the backend. Do not record the file again.

## Locale

`AGFormatter` uses the locale of the process. The files have the locale of the machine that made them. A test with a different locale is skipped. The tests set the time zone to UTC.

## Record the files again

Do this only when a change makes the result more correct. Record each such change in the migration plan.

```bash
AGFIT_RECORD_GOLDEN=1 xcrun swift test --filter AGFitGolden
```

If you record the fork snapshots again, record `garmin-differences/` again in the same commit.

A test that records a file fails. Check the change with `git diff`, then run the tests again.
