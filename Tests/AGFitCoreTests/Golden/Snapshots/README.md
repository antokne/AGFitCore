# Golden snapshots

These files are the Phase 1 test baseline of the FIT SDK migration. The fork (`FitDataProtocol`) made them. The Garmin SDK backend must give the same files.

- `<fixture>.json`: one fixture file. It has the message counts and order, the timeline text of each message, the summary card values and the chart samples. `AGFitGoldenFileTests` makes it.
- `conversion-<case>.json`: one Paused Record conversion of the ELEMNT ROAM file. `AGFitGoldenConversionTests` makes it.

Each array item is on its own line, so `git diff` shows the changed messages.

## Locale

`AGFormatter` uses the locale of the process. The files have the locale of the machine that made them. A test with a different locale is skipped. The tests set the time zone to UTC.

## Record the files again

Do this only when a change makes the result more correct. Record each such change in the migration plan.

```bash
AGFIT_RECORD_GOLDEN=1 xcrun swift test --filter AGFitGolden
```

A test that records a file fails. Check the change with `git diff`, then run the tests again.
