# Performance (release build)

Each time is the best of 3 runs. Decode times do not include the canonical form.

## Fixture encode (7893 messages)

| step | time |
|---|---|
| Garmin: make messages with the typed setters | 1829 ms |
| Garmin: Encoder.write and close | 149 ms |
| fork: make messages and FitFileEncoder.encode | 196 ms |

## Decode

| file | size | messages (Garmin) | Garmin decode | fork decode |
|---|---|---|---|---|
| fixture B (Garmin encoder) | 522937 | 7893 | 316 ms | 313 ms |
| fixture A (fork encoder) | 553109 | 7893 | 290 ms | 322 ms |
| 2022-01-05-12-09-29.fit | 427128 | 7557 | 460 ms | 443 ms |
| 2023-06-21-111726-Stradale.fit | 2388 | 48 | 2 ms | 2 ms |
| 2023-06-23-164718-Veloscope.fit | 48948 | 917 | 48 ms | 51 ms |
| 2026-11-27-033717-ELEMNT-ROAM-2373-556-0.fit | 199770 | 5356 | 183 ms | 227 ms |
| radar-disconnected.fit | 75799 | 1428 | 74 ms | 79 ms |
