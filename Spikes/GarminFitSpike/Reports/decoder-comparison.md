# Decoder comparison on real files

Expected: fork decoder. Actual: Garmin decoder. No difference is permitted.

## 2022-01-05-12-09-29.fit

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
- Fork decode error: none
- Garmin decode error (CRC check on): none
- Garmin decode error (CRC error ignored): none
- Garmin messages with expanded component fields: 7407
- Messages that are not in the Garmin profile (number: count): [(key: 22, value: 44), (key: 79, value: 1), (key: 140, value: 1), (key: 147, value: 7), (key: 288, value: 6), (key: 326, value: 23), (key: 327, value: 1)]
- Messages that the fork keeps as UnknownMessage (number: count): [(key: 13, value: 1), (key: 22, value: 44), (key: 79, value: 1), (key: 104, value: 29), (key: 140, value: 1), (key: 147, value: 7), (key: 216, value: 2), (key: 288, value: 6), (key: 326, value: 23), (key: 327, value: 1)]

## 2023-06-21-111726-Stradale.fit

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
- Fork decode error: none
- Garmin decode error (CRC check on): none
- Garmin decode error (CRC error ignored): none
- Garmin messages with expanded component fields: 0
- Messages that are not in the Garmin profile (number: count): []
- Messages that the fork keeps as UnknownMessage (number: count): []

## 2023-06-23-164718-Veloscope.fit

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
- Fork decode error: none
- Garmin decode error (CRC check on): none
- Garmin decode error (CRC error ignored): none
- Garmin messages with expanded component fields: 0
- Messages that are not in the Garmin profile (number: count): []
- Messages that the fork keeps as UnknownMessage (number: count): []

## 2026-11-27-033717-ELEMNT-ROAM-2373-556-0.fit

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
- Fork decode error: none
- Garmin decode error (CRC check on): none
- Garmin decode error (CRC error ignored): none
- Garmin messages with expanded component fields: 3366
- Messages that are not in the Garmin profile (number: count): [(key: 65280, value: 1722), (key: 65281, value: 2), (key: 65284, value: 36), (key: 65285, value: 87)]
- Messages that the fork keeps as UnknownMessage (number: count): [(key: 65281, value: 2), (key: 65284, value: 36), (key: 65285, value: 87)]

## radar-disconnected.fit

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
- Fork decode error: none
- Garmin decode error (CRC check on): none
- Garmin decode error (CRC error ignored): none
- Garmin messages with expanded component fields: 0
- Messages that are not in the Garmin profile (number: count): []
- Messages that the fork keeps as UnknownMessage (number: count): []

