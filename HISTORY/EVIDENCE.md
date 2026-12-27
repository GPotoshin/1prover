# Evidence map

This page says which document or log is authoritative for a claim, and which copies are historical. When two notes disagree, the newer dated evidence wins; when a note and an executable test disagree, the test wins and the note is corrected.

## Canonical evidence

| Claim | Authoritative evidence | Notes |
|---|---|---|
| Current verifier behaviour | `test/` plus the current `./odin-prover` | Tests are the contract. Run them before trusting any prose. |
| `collections/core` against the current tree | [`evidence/2026-12-26-core-collection-current-tree.md`](evidence/2026-12-26-core-collection-current-tree.md) | 49 proved, 13 trusted, 2 not verified; `enum u8` blocks the two archive procedures. |
| Focused acceptance of the new/replaced tests | [`evidence/2026-12-26-new-tests.md`](evidence/2026-12-26-new-tests.md) | Counting sort 11/11 normal; bytes 5/5; slices 5/5; self-formalisation 1/1; strict results recorded. |
| Full-suite result after the `old(x)` fix | [`evidence/2026-12-26-full-test-summary.md`](evidence/2026-12-26-full-test-summary.md), raw log in `playground/logs/archive/2026-12-26/logs/full-ffold-test.log` | 217 files, 996 procedures and lemmas, 775 proved, 207 not proved, no `_wrong … proved`. |
| Earlier full-suite result (F2) | [`evidence/2026-12-26-f2-full-summary.txt`](evidence/2026-12-26-f2-full-summary.txt) | 205 files, 962 procedures and lemmas, 742 proved. Kept for comparison. |
| Type and conversion audit | `playground/type_audit/` and `playground/type_audit/check.sh` | 72 verdicts. This is executable evidence, not a prose claim. |
| `old(x)` in `requires` fix | `playground/mistral/ff_old_a_fix.md`; `test/old_in_requires`; `test/wrong/old_in_requires.odin` | True case proves; false case is WRONG normally and unproved strictly. |
| Counting-sort generic proof | `test/toccata/counting_sort/counting_sort.odin`; original experiment in `playground/mistral/counting_sort_min_fast/` | 11/11 normal, about 8.9 s of work on the worker binary, 213 lines. The old concrete harness is archived. |
| Counting-sort failed strategies | `playground/mistral/counting_sort_modular/FRICTIONS.md`, `HISTORY/WHAT_DID_NOT_WORK.md` | The durable record of why the concrete harness existed. |
| Bit-vector shift errors | `playground/mistral/f2-full/bit-vector-localization.md` | Ten errors localized to `typed4_wrong`, `power_wrong`, `one_bit_wrong`; root cause still open. |
| Bytes collection proof | `test/collections/bytes/` | 5/5 normal and strict; `#reverse for` and byte-slice contracts. |
| Generic slice proof | `test/collections/slices/` | 5/5 normal and strict; `$T/[]$E` polymorphism and zero-invariant loops. |
| Self-formalisation proof | `test/self_formalisation/leave_out_int/` | 1/1 normal and strict; dynamic slices in odin-prover's own kernel. |
| Acceptance procedure | `playground/opus_codex/try.sh` | Runs Odin, a normal proof run, and a strict run that looks for false proofs. |
| Orchestration and decisions | `playground/opus_codex/opus.md` and the mailbox files | O-013 is the current decision on strict mode and counting sort. |
| Archive contents | `playground/logs/archive/2026-12-26/manifest.md` | Exact old and new paths. |

## Research documents

These are the narrative sources. They are not all current; dates and corrections matter.

- [`playground/REGRESSION_CHECK_DEC26.md`](../playground/REGRESSION_CHECK_DEC26.md) — regression sweep and mutation methodology.
- [`playground/COLLECTIONS_AND_SELF_FORMALISATION.md`](../playground/COLLECTIONS_AND_SELF_FORMALISATION.md) — `core:` and self-formalisation results, including real bugs found.
- [`playground/ODIN_PROVER_PROOF_FILES.md`](../playground/ODIN_PROVER_PROOF_FILES.md) — proof-file format and sidecar behaviour.
- [`playground/ROADMAP_NOTES.md`](../playground/ROADMAP_NOTES.md) — unsupported-feature roadmap.
- [`playground/REPORT.md`](../REPORT.md) — broad status report.
- [`playground/DATA_ORIENTED_PLAN.md`](../DATA_ORIENTED_PLAN.md) — data-oriented experiment; conclusion was that repeated work, not layout, was the cost.
- [`playground/BUGS_AND_FRICTION.md`](../playground/BUGS_AND_FRICTION.md) — older friction list. Some entries are fixed; it is historical, not an open-issue list.
- [`playground/README.md`](../playground/README.md) — an external-review executive summary from 25 December. Useful as a snapshot, not as current documentation.

## Raw logs and binaries

Raw logs live in `playground/logs/archive/2026-12-26/`:

- `logs/f2-full/` — F2 test, wrong-example, wrong-lemma, and localization logs;
- `logs/full-ffold-test.log` — full run after the `old(x)` fix;
- `binaries/` — old `odin-prover_head`, `odin-prover_dbg`, and dSYM files;
- `raw-indexes/` — downloaded HTML and path lists used to choose Toccata ports.

The active binary is `./odin-prover` at the repository root, rebuilt by `make`. The pinned 26-December binary `playground/mistral/odin-prover-f2`, its dSYM, the archived 26-December builds under `playground/logs/archive/2026-12-26/binaries/`, and the pre-rename `fafnir.dSYM` were deleted on 27 December by George's approval: see [CLEANUP-2026-12-27.md](CLEANUP-2026-12-27.md). Commands in `test/toccata/*/FRICTIONS.md` that name `odin-prover-f2` are evidence of past runs, not reproducible instructions. Build output is now in `.gitignore`.

Retention rule: keep a raw log only if it is the sole evidence of an unresolved failure, a regression comparison, or a published number. Otherwise keep the summary line, the command, and the conclusion in `HISTORY/`.

## Cleanup policy

1. **Capture before delete.** A log may be deleted only after its conclusion, reproducer, and exact command are in `HISTORY/` or a test.
2. **Archive before delete.** Move to `playground/logs/archive/<date>/` with a manifest entry; do not remove in place.
3. **Never delete a test or a failing reproducer** that is referenced by an open issue.
4. **Never delete the only copy of a false-proof witness.** False proofs are the most valuable evidence the project has.
5. **Keep the tree buildable.** Removing a source file that a package imports is not cleanup.
6. **Do not rewrite history files to hide a wrong prediction.** Add a dated correction and keep the original reasoning; the point of this folder is to preserve the path, including its dead ends.

## Open evidence still needed

- A minimal reproducer for the map-insertion panic at `base/runtime/dynamic_map_internal.odin(380:4)`.
- A root cause and regression for the ten bit-vector shift errors.
- An explanation of the fresh-`HOME` strict timeout versus the 21.73 s normal-`HOME` run.
- The post-migration full-suite result for the generic counting-sort proof and the two new collection/self-formalisation folders.
- A re-run of the 72-verdict type audit against the next accepted binary.
