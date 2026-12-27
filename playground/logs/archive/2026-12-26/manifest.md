# Archive batch — 2026-12-26

This batch preserves stale logs and old build artefacts. It is not a deletion list. Original paths are recorded so historical notes remain understandable.

## Moved here

### Old debug/experiment binaries

| Original path | Archived path | Reason |
| --- | --- | --- |
| `playground/odin-prover_head` | `binaries/odin-prover_head` | Old experiment binary; superseded and reproducible |
| `playground/odin-prover_dbg` | `binaries/odin-prover_dbg` | Old debug binary; superseded and reproducible |
| `playground/odin-prover_dbg.dSYM` | `binaries/odin-prover_dbg.dSYM/` | Debug symbols for the old binary |

The active worker binary `playground/mistral/odin-prover-f2` was **not** moved. Opus requires it to stop being used once the new shared binary is accepted.

### Fixed diagnostic logs

The raw logs from the old two-process full runs and fixed localizations are under `logs/`. Their conclusions remain in `HISTORY/FRICTIONS_AND_FIXES.md` and `playground/mistral/AUDIT.md`.

| Original path | Archived path |
| --- | --- |
| `playground/mistral/f2-full/test.log` | `logs/f2-full/test.log` |
| `playground/mistral/f2-full/wrong-examples.log` | `logs/f2-full/wrong-examples.log` |
| `playground/mistral/f2-full/wrong-lemmas.log` | `logs/f2-full/wrong-lemmas.log` |
| `playground/mistral/f2-full/localize-*.log` | `logs/f2-full/` |
| `playground/mistral/full-ffold-test.log` | `logs/full-ffold-test.log` |

The canonical summary `playground/mistral/f2-full/summary.txt` and the focused `ff_old_*` evidence stay in place while the history is completed.

### Raw source indexes

| Original path | Archived path | Reason |
| --- | --- | --- |
| `playground/mistral/why3-examples.html` | `raw-indexes/why3-examples.html` | Raw fetched gallery HTML; conclusions are in history |
| `playground/mistral/why3-example-dirs.txt` | `raw-indexes/why3-example-dirs.txt` | Generated directory listing |
| `playground/mistral/why3-example-paths.txt` | `raw-indexes/why3-example-paths.txt` | Generated path listing |
| `playground/mistral/why3-mirror-files.txt` | `raw-indexes/why3-mirror-files.txt` | Generated mirror index |

The blobless `why3-mirror/` and selected `why3-sources/` remain available for reproduction.

### OS artefacts

`/.DS_Store` moved to `os-artifacts/.DS_Store`. It is not evidence and can be deleted later without review.

### Retired tests

| Original path | Archived path | Reason |
| --- | --- | --- |
| `test/toccata/counting_sort/counting_sort.odin` (concrete `[0,1,0]` harness) | `retired-tests/counting_sort_concrete_harness.odin` | Replaced by the generic 11/11 proof per Opus O-013. SHA-256 `7e86909a18f90b2c6caadcb7934da275392c5505c28412171bd32b9ddb4b6723`. |

The replacement source in `test/toccata/counting_sort/counting_sort.odin` is SHA-256 `a3d79378dcf9801b1644810b6d85bae1464a6ab31403327737b9fbcc04384265`.

## Not moved

- `playground/opus_codex/` — active coordination.
- `playground/mistral/AUDIT.md` — append-only audit.
- `playground/mistral/odin-prover-f2` and its dSYM — active worker binary.
- `playground/mistral/counting_sort_*` — source experiments; the generic result is now integrated in `test/toccata/counting_sort`, the concrete harness is in `retired-tests/`.
- `playground/mistral/ff_old_*` — current bug-fix evidence.
- source, `.odin-prover` proofs, `test/`, and `collections/`.

## Verification

After archiving, the following must still resolve or be intentionally documented:

- `playground/mistral/f2-full/summary.txt`
- `playground/mistral/ff_old_a_fix.md`
- `playground/mistral/AUDIT.md`
- `playground/mistral/counting_sort_min_fast/try_sh.log`
- `playground/mistral/counting_sort_modular/FEEDBACK.md`
