# Paused Records: conversion checks

Fork: `AGFitPausedRecordConverter` then `AGFitWriter`. Garmin: `GarminPausedRecordConverter` (spike port) then `Encoder`. The summary messages are not rebuilt.

## all of the 5 s pause

Timer event types in the file: ["start": 4, "stopAll": 4]

Converted: fork 5, Garmin 5. Fork added distance 0.0 m, removed 2 event(s), added 0 event(s).

After the conversion (fork file): 7205 Records, 663 Paused Records.

## fork file read by Garmin (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7205 | 7205 | 0 | 0 |
| 21 | 6 | 6 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 663 | 663 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin file read by fork (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7205 | 7205 | 0 | 0 |
| 21 | 6 | 6 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 663 | 663 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin file read by Garmin (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7205 | 7205 | 0 | 0 |
| 21 | 6 | 6 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 663 | 663 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## the first 30 Paused Records of the 60 s pause (before the Lap)

Timer event types in the file: ["stopAll": 4, "start": 4]

Converted: fork 30, Garmin 30. Fork added distance 0.0 m, removed 1 event(s), added 0 event(s).

After the conversion (fork file): 7230 Records, 638 Paused Records.

## fork file read by Garmin (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7230 | 7230 | 0 | 0 |
| 21 | 7 | 7 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 638 | 638 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin file read by fork (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7230 | 7230 | 0 | 0 |
| 21 | 7 | 7 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 638 | 638 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin file read by Garmin (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7230 | 7230 | 0 | 0 |
| 21 | 7 | 7 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 638 | 638 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## the middle 100 Paused Records of the 10 min pause

Timer event types in the file: ["start": 4, "stopAll": 4]

Converted: fork 100, Garmin 100. Fork added distance 0.0 m, removed 0 event(s), added 2 event(s).

After the conversion (fork file): 7300 Records, 568 Paused Records.

## fork file read by Garmin (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7300 | 7300 | 0 | 0 |
| 21 | 10 | 10 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 568 | 568 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin file read by fork (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7300 | 7300 | 0 | 0 |
| 21 | 10 | 10 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 568 | 568 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin file read by Garmin (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7300 | 7300 | 0 | 0 |
| 21 | 10 | 10 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 568 | 568 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## the trailing Paused Records before the Session

Timer event types in the file: ["stopAll": 4, "start": 4]

Converted: fork 3, Garmin 3. Fork added distance 0.0 m, removed 1 event(s), added 0 event(s).

After the conversion (fork file): 7203 Records, 665 Paused Records.

## fork file read by Garmin (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7203 | 7203 | 0 | 0 |
| 21 | 7 | 7 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 665 | 665 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin file read by fork (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7203 | 7203 | 0 | 0 |
| 21 | 7 | 7 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 665 | 665 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin file read by Garmin (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7203 | 7203 | 0 | 0 |
| 21 | 7 | 7 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 665 | 665 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## ROAM: all of the first pause

Timer event types in the file: ["stop": 10, "stopAll": 1, "start": 10]

Converted: fork 12, Garmin 12. Fork added distance 5.567548729948044 m, removed 2 event(s), added 0 event(s).

After the conversion (fork file): 3377 Records, 1710 Paused Records.

## fork file read by Garmin (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 8 | 5 | 5 | 0 | 0 |
| 9 | 6 | 6 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 3377 | 3377 | 0 | 0 |
| 21 | 20 | 20 | 0 | 0 |
| 23 | 71 | 71 | 0 | 0 |
| 26 | 1 | 1 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 142 | 4 | 4 | 0 | 0 |
| 206 | 16 | 16 | 0 | 0 |
| 207 | 14 | 14 | 0 | 0 |
| 65280 | 1710 | 1710 | 0 | 0 |
| 65281 | 2 | 2 | 0 | 0 |
| 65284 | 36 | 36 | 0 | 0 |
| 65285 | 87 | 87 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin file read by fork (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 8 | 5 | 5 | 0 | 0 |
| 9 | 6 | 6 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 3377 | 3377 | 0 | 3320 |
| 21 | 20 | 20 | 0 | 0 |
| 23 | 71 | 71 | 0 | 0 |
| 26 | 1 | 1 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 142 | 4 | 4 | 0 | 0 |
| 206 | 16 | 16 | 0 | 0 |
| 207 | 14 | 14 | 0 | 0 |
| 65280 | 1710 | 1710 | 0 | 1710 |
| 65281 | 2 | 2 | 0 | 0 |
| 65284 | 36 | 36 | 0 | 0 |
| 65285 | 87 | 87 | 0 | 0 |

Summary of differences (kind, message, field: count):
- ok   value differs by one step, msg 20, field 5: 3320x. First: ok   #119 msg 20 value differs by one step 5: 72420000 expected, 73420000 actual [permitted: rounding, one scale step]
- ok   value differs by one step, msg 65280, field 5: 1710x. First: ok   #304 msg 65280 value differs by one step 5: BF090200 expected, C0090200 actual [permitted: rounding, one scale step]
## Garmin file read by Garmin (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 8 | 5 | 5 | 0 | 0 |
| 9 | 6 | 6 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 3377 | 3377 | 0 | 3320 |
| 21 | 20 | 20 | 0 | 0 |
| 23 | 71 | 71 | 0 | 0 |
| 26 | 1 | 1 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 142 | 4 | 4 | 0 | 0 |
| 206 | 16 | 16 | 0 | 0 |
| 207 | 14 | 14 | 0 | 0 |
| 65280 | 1710 | 1710 | 0 | 1710 |
| 65281 | 2 | 2 | 0 | 0 |
| 65284 | 36 | 36 | 0 | 0 |
| 65285 | 87 | 87 | 0 | 0 |

Summary of differences (kind, message, field: count):
- ok   value differs by one step, msg 20, field 5: 3320x. First: ok   #119 msg 20 value differs by one step 5: 72420000 expected, 73420000 actual [permitted: rounding, one scale step]
- ok   value differs by one step, msg 65280, field 5: 1710x. First: ok   #304 msg 65280 value differs by one step 5: BF090200 expected, C0090200 actual [permitted: rounding, one scale step]
## ROAM: the middle of the second pause

Timer event types in the file: ["stop": 10, "stopAll": 1, "start": 10]

Converted: fork 9, Garmin 9. Fork added distance 0.0 m, removed 0 event(s), added 2 event(s).

After the conversion (fork file): 3374 Records, 1713 Paused Records.

## fork file read by Garmin (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 8 | 5 | 5 | 0 | 0 |
| 9 | 6 | 6 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 3374 | 3374 | 0 | 0 |
| 21 | 24 | 24 | 0 | 0 |
| 23 | 71 | 71 | 0 | 0 |
| 26 | 1 | 1 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 142 | 4 | 4 | 0 | 0 |
| 206 | 16 | 16 | 0 | 0 |
| 207 | 14 | 14 | 0 | 0 |
| 65280 | 1713 | 1713 | 0 | 0 |
| 65281 | 2 | 2 | 0 | 0 |
| 65284 | 36 | 36 | 0 | 0 |
| 65285 | 87 | 87 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin file read by fork (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 8 | 5 | 5 | 0 | 0 |
| 9 | 6 | 6 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 3374 | 3374 | 0 | 0 |
| 21 | 24 | 24 | 0 | 0 |
| 23 | 71 | 71 | 0 | 0 |
| 26 | 1 | 1 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 142 | 4 | 4 | 0 | 0 |
| 206 | 16 | 16 | 0 | 0 |
| 207 | 14 | 14 | 0 | 0 |
| 65280 | 1713 | 1713 | 0 | 0 |
| 65281 | 2 | 2 | 0 | 0 |
| 65284 | 36 | 36 | 0 | 0 |
| 65285 | 87 | 87 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin file read by Garmin (expected: fork file read by fork)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 8 | 5 | 5 | 0 | 0 |
| 9 | 6 | 6 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 3374 | 3374 | 0 | 0 |
| 21 | 24 | 24 | 0 | 0 |
| 23 | 71 | 71 | 0 | 0 |
| 26 | 1 | 1 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 142 | 4 | 4 | 0 | 0 |
| 206 | 16 | 16 | 0 | 0 |
| 207 | 14 | 14 | 0 | 0 |
| 65280 | 1713 | 1713 | 0 | 0 |
| 65281 | 2 | 2 | 0 | 0 |
| 65284 | 36 | 36 | 0 | 0 |
| 65285 | 87 | 87 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
