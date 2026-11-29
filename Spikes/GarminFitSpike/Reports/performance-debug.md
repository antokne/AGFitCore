# Performance (debug build)

Each time is the best of 3 runs. Decode times do not include the canonical form.

## Fixture encode (7893 messages)

| step | time |
|---|---|
| Garmin: make messages with the typed setters | 23844 ms |
| Garmin: Encoder.write and close | 477 ms |
| fork: make messages and FitFileEncoder.encode | 942 ms |

## Decode

| file | size | messages (Garmin) | Garmin decode | fork decode |
|---|---|---|---|---|
| fixture B (Garmin encoder) | 522937 | 7893 | 2353 ms | 950 ms |
| fixture A (fork encoder) | 553109 | 7893 | 2249 ms | 992 ms |
| 2022-01-05-12-09-29.fit | 427128 | 7557 | 2642 ms | 1334 ms |
| 2023-06-21-111726-Stradale.fit | 2388 | 48 | 11 ms | 7 ms |
| 2023-06-23-164718-Veloscope.fit | 48948 | 917 | 282 ms | 162 ms |
| 2026-11-27-033717-ELEMNT-ROAM-2373-556-0.fit | 199770 | 5356 | 1250 ms | 721 ms |
| radar-disconnected.fit | 75799 | 1428 | 434 ms | 245 ms |
