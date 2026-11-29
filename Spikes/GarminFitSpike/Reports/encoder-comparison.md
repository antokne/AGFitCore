# Encoder comparison

Fixture: 7893 messages, 7868 Records and Paused Records (668 Paused Records).

Debug build. Use the release numbers in `performance.md` for speed.

| step | time | size (bytes) |
|---|---|---|
| fork encode (A) | 1146 ms | 553109 |
| Garmin encode (B) | 30372 ms | 522937 |
| fork decode A | 1357 ms | |
| Garmin decode A | 2699 ms | |
| fork decode B | 1090 ms | |
| Garmin decode B | 2793 ms | |

Fork developer values that `addDeveloperData` did not encode: [:]

Garmin decoder: messages with expanded component fields (left out of the canonical form): A 4, B 7204.

# Check 1: Garmin file (B) against the source. No difference permitted.

## B decoded by fork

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
## B decoded by Garmin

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
# Check 2: fork decoder and Garmin decoder on file A. They must agree.

## A: fork decoder (expected) and Garmin decoder (actual)

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 1 |
| 19 | 3 | 3 | 0 | 0 |
| 20 | 7200 | 7200 | 0 | 0 |
| 21 | 8 | 8 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 0 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 668 | 668 | 0 | 0 |

Summary of differences (kind, message, field: count):
- ok   developer value, msg 18, field dev 1/2: 1x. First: ok   #7883 msg 18 developer value dev 1/2: 5370696B652042696B650000000000EA expected, 5370696B652042696B650000000000EFBFBD actual [permitted: Garmin changes invalid UTF-8 to U+FFFD. The fork keeps the bytes]
# Check 3: fork file (A) against the source, with the known fork behaviors permitted.

## A decoded by fork

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 1 |
| 19 | 3 | 3 | 0 | 1 |
| 20 | 7200 | 7200 | 0 | 15101 |
| 21 | 8 | 8 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 12 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 668 | 668 | 0 | 668 |

Summary of differences (kind, message, field: count):
- ok   developer value, msg 18, field dev 1/2: 1x. First: ok   #7883 msg 18 developer value dev 1/2: 5370696B652042696B65 expected, 5370696B652042696B650000000000EA actual [permitted: FORK DEFECT: a String developer value writes the bytes of the Swift String value, not UTF-8 text]
- ok   extra field, msg 206, field 6: 6x. First: ok   #-1 msg 206 extra field 6: 01 [permitted: fork writes the default scale (1) and offset (0) in each field description]
- ok   extra field, msg 206, field 7: 6x. First: ok   #-1 msg 206 extra field 7: 00 [permitted: fork writes the default scale (1) and offset (0) in each field description]
- ok   same value in the enhanced field, msg 20, field 2/78: 7200x. First: ok   #5 msg 20 same value in the enhanced field 2/78: 6009 in 2, 60090000 in 78 [permitted: fork writes altitude in enhanced_altitude (78)]
- ok   same value in the enhanced field, msg 20, field 6/73: 7142x. First: ok   #5 msg 20 same value in the enhanced field 6/73: 401F in 6, 401F0000 in 73 [permitted: fork writes speed in enhanced_speed (73)]
- ok   same value in the enhanced field, msg 20, field 6/73 (one step): 58x. First: ok   #9 msg 20 same value in the enhanced field 6/73 (one step): 5B1F in 6, 5A1F0000 in 73 [permitted: fork writes speed in enhanced_speed (73), and rounding, one scale step]
- ok   same value in the enhanced field, msg 65280, field 6/73: 668x. First: ok   #1806 msg 65280 same value in the enhanced field 6/73: 0000 in 6, 00000000 in 73 [permitted: fork writes speed in enhanced_speed (73)]
- ok   value differs by one step, msg 19, field 9: 1x. First: ok   #7882 msg 19 value differs by one step 9: 47011C00 expected, 46011C00 actual [permitted: rounding, one scale step]
- ok   value differs by one step, msg 20, field 5: 337x. First: ok   #9 msg 20 value differs by one step 5: A50F0000 expected, A40F0000 actual [permitted: rounding, one scale step]
- ok   value differs by one step, msg 20, field 9: 364x. First: ok   #29 msg 20 value differs by one step 9: 1D00 expected, 1C00 actual [permitted: rounding, one scale step]
## A decoded by Garmin

| msg | expected | actual | failures | permitted |
|---|---|---|---|---|
| 0 | 1 | 1 | 0 | 0 |
| 18 | 1 | 1 | 0 | 1 |
| 19 | 3 | 3 | 0 | 1 |
| 20 | 7200 | 7200 | 0 | 15101 |
| 21 | 8 | 8 | 0 | 0 |
| 23 | 3 | 3 | 0 | 0 |
| 34 | 1 | 1 | 0 | 0 |
| 206 | 6 | 6 | 0 | 12 |
| 207 | 2 | 2 | 0 | 0 |
| 65280 | 668 | 668 | 0 | 668 |

Summary of differences (kind, message, field: count):
- ok   developer value, msg 18, field dev 1/2: 1x. First: ok   #7883 msg 18 developer value dev 1/2: 5370696B652042696B65 expected, 5370696B652042696B650000000000EFBFBD actual [permitted: FORK DEFECT: a String developer value writes the bytes of the Swift String value, not UTF-8 text]
- ok   extra field, msg 206, field 6: 6x. First: ok   #-1 msg 206 extra field 6: 01 [permitted: fork writes the default scale (1) and offset (0) in each field description]
- ok   extra field, msg 206, field 7: 6x. First: ok   #-1 msg 206 extra field 7: 00 [permitted: fork writes the default scale (1) and offset (0) in each field description]
- ok   same value in the enhanced field, msg 20, field 2/78: 7200x. First: ok   #5 msg 20 same value in the enhanced field 2/78: 6009 in 2, 60090000 in 78 [permitted: fork writes altitude in enhanced_altitude (78)]
- ok   same value in the enhanced field, msg 20, field 6/73: 7142x. First: ok   #5 msg 20 same value in the enhanced field 6/73: 401F in 6, 401F0000 in 73 [permitted: fork writes speed in enhanced_speed (73)]
- ok   same value in the enhanced field, msg 20, field 6/73 (one step): 58x. First: ok   #9 msg 20 same value in the enhanced field 6/73 (one step): 5B1F in 6, 5A1F0000 in 73 [permitted: fork writes speed in enhanced_speed (73), and rounding, one scale step]
- ok   same value in the enhanced field, msg 65280, field 6/73: 668x. First: ok   #1806 msg 65280 same value in the enhanced field 6/73: 0000 in 6, 00000000 in 73 [permitted: fork writes speed in enhanced_speed (73)]
- ok   value differs by one step, msg 19, field 9: 1x. First: ok   #7882 msg 19 value differs by one step 9: 47011C00 expected, 46011C00 actual [permitted: rounding, one scale step]
- ok   value differs by one step, msg 20, field 5: 337x. First: ok   #9 msg 20 value differs by one step 5: A50F0000 expected, A40F0000 actual [permitted: rounding, one scale step]
- ok   value differs by one step, msg 20, field 9: 364x. First: ok   #29 msg 20 value differs by one step 9: 1D00 expected, 1C00 actual [permitted: rounding, one scale step]
# Decode errors

- A fork: none
- A Garmin: none
- B fork: none
- B Garmin: none
