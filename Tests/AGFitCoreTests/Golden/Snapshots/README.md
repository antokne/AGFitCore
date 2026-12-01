# Golden snapshots

These files are the test baseline of AGFitCore. The Garmin FIT Swift SDK decoder made them.

- `<fixture>.json`: one fixture file. It has the message counts and order, the timeline text of each message, the summary card values and the chart samples. `AGFitGoldenFileTests` makes it.
- `conversion-<case>.json`: one Paused Record conversion of the ELEMNT ROAM file. `AGFitGoldenConversionTests` makes it.
- `recording-radar.json`: a ride with radar data that `AGFitAccumulatorConverter` writes, as Veloscope does. `AGFitGoldenRecordingTests` makes it.

Each array item is on its own line, so `git diff` shows the changed messages.

## History

Phase 1 of the FIT SDK migration recorded these files with the fork (`FitDataProtocol`). Phases 3 and 4 compared the Garmin decoder with them, and kept each difference in a list (`garmin-differences/`). Each difference was one of these:

- A result that is more correct than the fork result. For example, a message that the Garmin profile knows shows its profile fields, and not "Unknown 104" or "Sorry, not implemented yet."
- A permitted rounding difference. For example, a speed of 10.45 m/s shows as 10.4, because the fork value is 10.4500001 and the Garmin value is 10.4499999.
- A fork defect. For example, the fork does not decode a big-endian `grade`, so a Record shows no grade with the fork and `Grde:-1.3%` with Garmin.

Phase 5 recorded the files again with the Garmin decoder, and removed the lists. The last commit with the lists is `84516ef` (AGFitCore 1.0.0).

## Locale

`AGFormatter` uses the locale of the process. The files have the locale of the machine that made them. A test with a different locale is skipped. The tests set the time zone to UTC.

## Record the files again

Do this only when a change makes the result more correct. Record each such change in the commit message.

```bash
AGFIT_RECORD_GOLDEN=1 swift test --filter AGFitGolden
```

A test that records a file fails. Check the change with `git diff`, then run the tests again.
