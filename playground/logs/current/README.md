# Current logs

Put only active diagnostics here. Use a timestamped descriptive name:

```text
YYYY-MM-DD-<worker>-<topic>-<purpose>.log
```

When the work is resolved:

1. record the exact conclusion and reproducer in `HISTORY/FRICTIONS_AND_FIXES.md`;
2. move the log to a dated batch under `playground/logs/archive/`;
3. add the move to that batch's `manifest.md`.

Do not create generic `try_sh.log`, `hints.log`, or `strict.log` files in source folders.
