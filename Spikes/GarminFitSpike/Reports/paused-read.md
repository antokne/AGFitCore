# Paused Records: read checks

Fixture: 668 Paused Records, 334 with developer fields.

| file | decoder | count | same position | same fields | same developer fields | AGFitReader type |
|---|---|---|---|---|---|---|
| B (Garmin) | fork | 668 | true | true | true | 668 PausedMessage |
| B (Garmin) | Garmin | 668 | true | true | true | 668 PausedMessage |
| A (fork) | fork | 668 | true | true | true | 668 PausedMessage |
| A (fork) | Garmin | 668 | true | true | true | 668 PausedMessage |

ELEMNT ROAM file: Garmin decoder gives 1722 messages 65280 (name "unknown"), AGFitReader gives 1722 PausedMessage.
