# odin-prover logs

This directory separates active evidence from historical evidence. It does not replace `HISTORY/`: every archived log must have a conclusion or manifest entry there.

## Layout

```text
playground/logs/
  README.md
  current/                 # active worker logs; keep small and named by date/topic
  archive/
    2026-12-26/            # dated, immutable evidence batches
      manifest.md
      binaries/
      logs/
      raw-indexes/
      os-artifacts/
```

## Naming

Use:

```text
YYYY-MM-DD-<worker>-<topic>-<purpose>.log
```

Examples:

```text
2026-12-26-mistral-ff-old-fix.log
2026-12-26-mistral-full-test.log
```

Do not create a new `try_sh.log`, `hints.log`, or `strict.log` in a source folder. Put it in `current/` or an archive batch and link the conclusion in `HISTORY/FRICTIONS_AND_FIXES.md` or `HISTORY/EVIDENCE.md`.

## Retention

- `current/` is for unresolved or recently active work only.
- An archived log is kept because it is unique evidence, not because it is old.
- A fixed diagnostic log may be discarded after its exact result and reproducer are recorded in `HISTORY/`.
- Never archive and delete the same evidence in one step. Copy or move first, then verify the history entry, then remove only with explicit approval.
- Keep the accepted full-suite summary and any unresolved-bug evidence even after cleanup.

## Archive rule

No files are deleted by this directory. Old logs and binaries are moved here so that provenance survives. A separate, explicitly approved cleanup may remove a reproducible artefact later.
