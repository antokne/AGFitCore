# Round trip: read, save, read again

Expected: the original file, decoded by the fork. No difference is permitted.

# fixture B (Garmin encoder)

Sizes: original 522937, fork save 522937, Garmin save 522933 bytes.

## fork save, read by fork

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7200 | 7200 | 0 | 0 |
| 21 | 8 | 8 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 668 | 668 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## fork save, read by Garmin

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7200 | 7200 | 0 | 0 |
| 21 | 8 | 8 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 668 | 668 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin save, read by fork

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7200 | 7200 | 0 | 0 |
| 21 | 8 | 8 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 668 | 668 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin save, read by Garmin

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7200 | 7200 | 0 | 0 |
| 21 | 8 | 8 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 668 | 668 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
# 2022-01-05-12-09-29.fit

Sizes: original 427128, fork save 435274, Garmin save 420859 bytes.

## fork save, read by fork

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 2 | 1 | 1 | 0 | 0 |
| 3 | 1 | 1 | 0 | 0 |
| 7 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 13 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 7405 | 7405 | 0 | 0 |
| 21 | 3 | 3 | 0 | 0 |
| 22 | 44 | 44 | 0 | 0 |
| 23 | 17 | 17 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 49 | 1 | 1 | 0 | 0 |
| 79 | 1 | 1 | 0 | 0 |
| 104 | 29 | 29 | 0 | 0 |
| 140 | 1 | 1 | 0 | 0 |
| 147 | 7 | 7 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |
| 216 | 2 | 2 | 0 | 0 |
| 288 | 6 | 6 | 0 | 0 |
| 326 | 23 | 23 | 0 | 0 |
| 327 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## fork save, read by Garmin

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 2 | 1 | 1 | 0 | 0 |
| 3 | 1 | 1 | 0 | 0 |
| 7 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 13 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 7405 | 7405 | 0 | 0 |
| 21 | 3 | 3 | 0 | 0 |
| 22 | 44 | 44 | 0 | 0 |
| 23 | 17 | 17 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 49 | 1 | 1 | 0 | 0 |
| 79 | 1 | 1 | 0 | 0 |
| 104 | 29 | 29 | 0 | 0 |
| 140 | 1 | 1 | 0 | 0 |
| 147 | 7 | 7 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |
| 216 | 2 | 2 | 0 | 0 |
| 288 | 6 | 6 | 0 | 0 |
| 326 | 23 | 23 | 0 | 0 |
| 327 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin save, read by fork

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 2 | 1 | 1 | 0 | 0 |
| 3 | 1 | 1 | 0 | 0 |
| 7 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 13 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 7405 | 7405 | 0 | 0 |
| 21 | 3 | 3 | 0 | 0 |
| 22 | 44 | 44 | 0 | 0 |
| 23 | 17 | 17 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 49 | 1 | 1 | 0 | 0 |
| 79 | 1 | 1 | 0 | 0 |
| 104 | 29 | 29 | 0 | 0 |
| 140 | 1 | 1 | 0 | 0 |
| 147 | 7 | 7 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |
| 216 | 2 | 2 | 0 | 0 |
| 288 | 6 | 6 | 0 | 0 |
| 326 | 23 | 23 | 0 | 0 |
| 327 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin save, read by Garmin

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 2 | 1 | 1 | 0 | 0 |
| 3 | 1 | 1 | 0 | 0 |
| 7 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 13 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 7405 | 7405 | 0 | 0 |
| 21 | 3 | 3 | 0 | 0 |
| 22 | 44 | 44 | 0 | 0 |
| 23 | 17 | 17 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 49 | 1 | 1 | 0 | 0 |
| 79 | 1 | 1 | 0 | 0 |
| 104 | 29 | 29 | 0 | 0 |
| 140 | 1 | 1 | 0 | 0 |
| 147 | 7 | 7 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |
| 216 | 2 | 2 | 0 | 0 |
| 288 | 6 | 6 | 0 | 0 |
| 326 | 23 | 23 | 0 | 0 |
| 327 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
# 2023-06-21-111726-Stradale.fit

Sizes: original 2388, fork save 2388, Garmin save 2369 bytes.

## fork save, read by fork

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 28 | 28 | 0 | 0 |
| 21 | 7 | 7 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## fork save, read by Garmin

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 28 | 28 | 0 | 0 |
| 21 | 7 | 7 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin save, read by fork

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 28 | 28 | 0 | 0 |
| 21 | 7 | 7 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin save, read by Garmin

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 28 | 28 | 0 | 0 |
| 21 | 7 | 7 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
# 2023-06-23-164718-Veloscope.fit

Sizes: original 48948, fork save 48948, Garmin save 48929 bytes.

## fork save, read by fork

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 877 | 877 | 0 | 0 |
| 21 | 27 | 27 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## fork save, read by Garmin

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 877 | 877 | 0 | 0 |
| 21 | 27 | 27 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin save, read by fork

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 877 | 877 | 0 | 0 |
| 21 | 27 | 27 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin save, read by Garmin

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 877 | 877 | 0 | 0 |
| 21 | 27 | 27 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
# 2026-11-27-033717-ELEMNT-ROAM-2373-556-0.fit

Sizes: original 199770, fork save 200136, Garmin save 200358 bytes.

## fork save, read by fork

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 8 | 5 | 5 | 0 | 0 |
| 9 | 6 | 6 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 3365 | 3365 | 0 | 0 |
| 21 | 22 | 22 | 0 | 0 |
| 23 | 71 | 71 | 0 | 0 |
| 26 | 1 | 1 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 142 | 4 | 4 | 0 | 0 |
| 206 | 16 | 16 | 0 | 0 |
| 207 | 14 | 14 | 0 | 0 |
| 65280 | 1722 | 1722 | 0 | 0 |
| 65281 | 2 | 2 | 0 | 0 |
| 65284 | 36 | 36 | 0 | 0 |
| 65285 | 87 | 87 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## fork save, read by Garmin

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 8 | 5 | 5 | 0 | 0 |
| 9 | 6 | 6 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 3365 | 3365 | 0 | 0 |
| 21 | 22 | 22 | 0 | 0 |
| 23 | 71 | 71 | 0 | 0 |
| 26 | 1 | 1 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 142 | 4 | 4 | 0 | 0 |
| 206 | 16 | 16 | 0 | 0 |
| 207 | 14 | 14 | 0 | 0 |
| 65280 | 1722 | 1722 | 0 | 0 |
| 65281 | 2 | 2 | 0 | 0 |
| 65284 | 36 | 36 | 0 | 0 |
| 65285 | 87 | 87 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin save, read by fork

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 8 | 5 | 5 | 0 | 0 |
| 9 | 6 | 6 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 3365 | 3365 | 0 | 0 |
| 21 | 22 | 22 | 0 | 0 |
| 23 | 71 | 71 | 0 | 0 |
| 26 | 1 | 1 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 142 | 4 | 4 | 0 | 0 |
| 206 | 16 | 16 | 0 | 0 |
| 207 | 14 | 14 | 0 | 0 |
| 65280 | 1722 | 1722 | 0 | 0 |
| 65281 | 2 | 2 | 0 | 0 |
| 65284 | 36 | 36 | 0 | 0 |
| 65285 | 87 | 87 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin save, read by Garmin

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 8 | 5 | 5 | 0 | 0 |
| 9 | 6 | 6 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 3365 | 3365 | 0 | 0 |
| 21 | 22 | 22 | 0 | 0 |
| 23 | 71 | 71 | 0 | 0 |
| 26 | 1 | 1 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 142 | 4 | 4 | 0 | 0 |
| 206 | 16 | 16 | 0 | 0 |
| 207 | 14 | 14 | 0 | 0 |
| 65280 | 1722 | 1722 | 0 | 0 |
| 65281 | 2 | 2 | 0 | 0 |
| 65284 | 36 | 36 | 0 | 0 |
| 65285 | 87 | 87 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
# radar-disconnected.fit

Sizes: original 75799, fork save 75799, Garmin save 75495 bytes.

## fork save, read by fork

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 1360 | 1360 | 0 | 0 |
| 21 | 55 | 55 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## fork save, read by Garmin

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 1360 | 1360 | 0 | 0 |
| 21 | 55 | 55 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin save, read by fork

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 1360 | 1360 | 0 | 0 |
| 21 | 55 | 55 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
## Garmin save, read by Garmin

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 12 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 0 |
| 19 | 1 | 1 | 0 | 0 |
| 20 | 1360 | 1360 | 0 | 0 |
| 21 | 55 | 55 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 7 | 7 | 0 | 0 |
| 207 | 1 | 1 | 0 | 0 |

Summary of differences (kind, message, field: count):
- none
