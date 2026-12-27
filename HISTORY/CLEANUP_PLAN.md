# Cleanup, history, and test-migration plan

Status: **Executed on 27 December 2026.** George approved the deletion list in his chat that day; what actually went, what was kept, and the facts that lived only in the deleted notes are in [CLEANUP-2026-12-27.md](CLEANUP-2026-12-27.md). Everything below is the plan as it was written before that approval, kept for the reasoning. New history/README/log folders are allowed. The first dated archive batch has moved stale logs, old experiment binaries, raw indexes, and OS artefacts under `playground/logs/archive/2026-12-26/`; their manifest records every original path. No accepted current source, proof, active coordination file, or current worker binary was moved; the replaced concrete counting-sort harness is preserved in `retired-tests/`.

## Goal

Make the repository understandable and maintainable without losing the lessons of the research:

- preserve a durable research history in `HISTORY/`;
- add a root README with the required vibecoded disclaimer first;
- remove only logs whose conclusions are already summarized elsewhere;
- put reusable playground proofs into `test/` only after they pass;
- define one predictable place and naming scheme for future logs;
- keep active coordination files and user work untouched.

## Non-negotiable safety rules

- Do not delete the only copy of a result before its conclusion and reproducer are recorded in `HISTORY/`.
- Do not delete source, tests, user-authored notes, or active binaries without an explicit entry in this plan and Opus approval.
- Do not use destructive git operations.
- Do not replace `./odin-prover` or a worker-owned binary during the process.
- Keep `playground/opus_codex/` coordination files and `playground/mistral/AUDIT.md` until their durable summaries are complete.
- Every migrated example gets a focused Odin check and `try.sh` run. A non-passing experiment stays in playground or is archived as evidence, not copied into `test/` as if accepted.

## Phase 1 — durable history (proposal)

Add/complete:

- `HISTORY/README.md` — index, timeline, short lessons, recording rules. **Drafted.**
- `HISTORY/WHAT_WORKED.md` — architecture and workflow that paid off. **Drafted.**
- `HISTORY/WHAT_DID_NOT_WORK.md` — dead ends and failed designs.
- `HISTORY/FRICTIONS_AND_FIXES.md` — dated bugs, symptoms, fixes, and open issues.
- `HISTORY/PORTING_PLAYBOOK.md` — repeatable port/acceptance procedure.
- `HISTORY/PERFORMANCE.md` — budget, measurements, noise warnings.
- `HISTORY/EVIDENCE.md` — canonical source documents, exact logs to keep, and per-file keep/archive/delete decisions.
- `HISTORY/evidence/` — only compact summaries or unique evidence; no duplicate multi-hundred-KB logs.

The history must explicitly capture the two biggest proof dead ends:

- recursive-count counting-sort / bridge / `use` / bounded-`k` attempts;
- the final modular `count_equal` decomposition and its strict-mode limitation.

## Phase 2 — root README

Create `/README.md` with the first visible content being:

> **100% VIBECODED.** Built for recreational purposes during vacations.

Then a dense, accurate guide:

- what odin-prover is and what it is not;
- quick-start build and run;
- a minimal verified example;
- clause syntax (`@Verif`, `.odin-prover`, multiline blocks);
- feature catalogue with short examples: automatic checks, loops/invariants, predicates, lemmas, `old`, `at`, `Nat`/`Zahl`, exact `Real`, built-ins, `.odin-prover` hashes;
- CLI/tool table;
- test layout and commands;
- known limitations and failure categories;
- links to `HISTORY/`, `REPORT.md`, and `collections/`.

No unverified example is put in the README; each nontrivial snippet is tested first.

## Phase 3 — log and artifact cleanup (requires approval)

### Keep as canonical evidence

- `playground/opus_codex/` — live coordination records.
- `playground/mistral/AUDIT.md` — append-only research/audit record until superseded by `HISTORY/`.
- `playground/mistral/ff_old_a_fix.md` and `ff_old_isolation.md` — compact fix evidence.
- `playground/mistral/f2-full/summary.txt` — canonical old full-suite summary.
- `playground/opus_codex/results/2026-12-26_first_proof_of_test.txt` — one canonical benchmark, if size is acceptable.
- One compact log/summary per accepted port, not every retry.

### Proposed deletion after summarizing

- fixed diagnostics: `localize-*.log`; preserve exact counts/timings in `HISTORY/FRICTIONS_AND_FIXES.md`;
- duplicate `try_sh.log`, `hints.log`, `without_isolation.log`, `strict_*.log` once their conclusions are in history;
- `playground/mistral/full-ffold-test.log` only after its summary and regression result are recorded;
- generated `odin-prover.dSYM` and `playground/odin-prover_dbg.dSYM` if reproducible;
- old binaries `playground/odin-prover_head` (~29 MB), `playground/odin-prover_dbg` (~30 MB), and their dSYMs, if no script still names them;
- stale `.DS_Store` and other editor/OS artefacts;
- superseded mirror/index text files (for example large raw gallery HTML), keeping provenance and the selected-source list.

### Do not delete without separate discussion

- `playground/mistral/odin-prover-f2` while it is the current accepted test binary;
- source `.odin`, proof `.odin-prover`, test directories, or anything under `playground/opus_codex/`;
- any raw log that is the only evidence for an unresolved bug (map panic, bit-vector errors, strict `use`).

## Phase 4 — logging convention

Proposal: create `playground/logs/` with:

```text
playground/logs/
  README.md          # naming, ownership, retention
  current/           # active worker logs, symlinked or moved when chosen
  archive/           # dated evidence that is no longer active
```

Rules:

- names like `2026-12-26-mistral-ff-old-fix.log`;
- every log gets a one-paragraph `*.summary.md` or an entry in `HISTORY/FRICTIONS_AND_FIXES.md`;
- `current/` is gitignored only if the user approves; otherwise keep it small and curated;
- no new `try_sh.log` in source folders; use a timestamped log directory.

This phase changes existing links, so it waits for Opus and for the `HISTORY/EVIDENCE.md` map.

## Phase 5 — migrate useful examples into `test/`

Only after each source is re-run with the accepted binary.

### Collections

Candidate source: `playground/collections/`:

- `slice_mono` — 7/8 proved; split the true procedures from `next_power_of_two_u64` (intentionally WRONG) so the positive test contains no known false claim.
- `slice_real` — selected zero-invariant `core:slice` procedures.
- `bytes_real` — `equal_loop`, `index_byte_simple`, `last_index_byte_simple`.
- `bits_real` — true `rotate_left8/64`, `is_power_of_two_u64`; do not copy tautological self-specs or the known-wrong `next_power_of_two_u64` into a positive folder.

Destination proposal: `test/collections/<topic>/`, with `main` runtime checks and `FRICTIONS.md`. Any deliberately false claim goes to `test/wrong/` with `_wrong` naming.

### Real `core:` sidecar proofs

Candidate source: `playground/core_real_proofs/`.

Migrate only files that currently pass in full:

- `diff.odin-prover` — 2/2;
- `deflate.odin-prover` — 2/2;
- `table.odin-prover` — 1/1;
- `decimal.odin-prover` — 3/3;
- `core_bytes.odin-prover` / `bytes_full.odin-prover` — only the passing subset;
- `core_slice.odin-prover` — only the passing subset;
- `core_bits.odin-prover` — `rotate_left8/64`, if hashes remain valid.

Keep partial files in playground or archive them as “partial, expected unsupported” evidence. Do not make `test/` green by weakening a contract.

Destination proposal:

```text
test/core_library/
  README.md       # exact expected status per file
  core_bits.odin-prover
  core_bytes.odin-prover
  core_slice.odin-prover
  diff.odin-prover
  deflate.odin-prover
  table.odin-prover
  decimal.odin-prover
```

The README tells the next person which files are full proofs, which are partial, and which blockers remain.

### Self-formalisation

Candidate source: `playground/self_formalisation/`.

- `leave_out_int` — proved, useful pure-kernel example;
- `intervals` — keep the true proof and clearly separate `interval_add_sound` as a known counterexample;
- `report_util` — only `line_in_file_scalar` is a positive proof; `line_in_file` is intentionally wrong until nil is guarded;
- `did_you_mean` and the `leave_out_*` bisections are historical repros, not positive tests.

Destination proposal: `test/self_formalisation/` only for the positive cases, with a README explaining that this is evidence about odin-prover's own kernel, not a proof of the whole executable.

### Other playground proofs

Review but do not automatically migrate:

- `playground/odin-prover_proofs/` (hash anchors/drift, core library);
- `playground/advent_of_code_2026/`;
- selected LeetCode/Codeforces examples, only if they add a feature not already covered by `test/`;
- `playground/cf` and `playground/isolated` are experiment archives, not test material by default.

## Phase 6 — verification

Before declaring cleanup complete:

```sh
odin check <each new test package> -no-entry-point -thread-count:2
ODIN_PROVER=<accepted new binary> sh playground/opus_codex/try.sh test/<new-folder>
sh playground/type_audit/check.sh <accepted new binary>
ODIN_PROVER=<accepted new binary> sh playground/opus_codex/try.sh test/wrong
```

Then a full non-destructive `test/` run, recording exact counts and any known unproved cases. Preserve the previous full summary for comparison.

## Proposed immediate order

1. Finish HISTORY chapters and EVIDENCE map. **(non-destructive)**
2. Draft and verify the root README. **(non-destructive)**
3. Ask Opus to approve Phase 3 and Phase 5 lists.
4. Archive conclusions, then move/delete only approved logs and binaries.
5. Add `playground/logs/` convention.
6. Migrate the green examples one folder at a time, verifying each.
7. Run full regression and update HISTORY with the result.

## Questions for Opus

1. Approve deleting the listed logs/binaries after history summaries, or should everything move to `HISTORY/evidence/` first?
2. Is `playground/logs/current` + `archive` acceptable, or do you want a different logging layout?
3. Which collections/self-formalisation proofs are approved for `test/` beyond the explicitly green candidates above?
4. Should `playground/mistral/odin-prover-f2` remain until the next whole-suite replacement?
5. May the root README and HISTORY edits be committed later, or should they remain uncommitted like the current tree?

## Progress · 2026-12-26

- **Phase 1 complete.** All eight history chapters exist, plus the two compact evidence summaries.
- **Phase 2 complete.** Root `README.md` starts with the required disclaimer and contains the feature catalogue and tested examples.
- **Phase 3 archive batch complete, no deletions.** Old binaries/dSYMs, fixed full-run and localization logs, raw indexes, and `.DS_Store` are under `playground/logs/archive/2026-12-26/`; `manifest.md` records exact old/new paths and hashes. Deletion still needs George's explicit list.
- **Phase 4 convention complete.** `playground/logs/README.md` and `current/README.md` define active names and retention.
- **Phase 5, counting sort complete.** `test/toccata/counting_sort` is the generic 11/11 proof; the concrete harness is archived in `retired-tests/` with its hash.
- **Phase 5, collections started.** `test/collections/bytes` migrated from `playground/collections/bytes_real`: 5/5 proved normally and strictly, `try.sh` accepts, `odin run` passes.
- **Phase 5, generic slices added.** `test/collections/slices` holds the five passing generic `core:slice` procedures: 5/5 normal and strict. `reverse` (needs an invariant) and `binary_search_by` (`<==>` parser limitation) stay in playground and are documented in the folder README.
- **Phase 5, self-formalisation started.** `test/self_formalisation/leave_out_int` migrated from `playground/self_formalisation/leave_out_int`: 1/1 proved normally and strictly, `try.sh` accepts, `odin run` passes. Its `main` covers middle/last/empty cases; the README limits the claim to the documented length property.
- **Phase 5, remaining candidates measured with the worker binary.** `slice_mono` is 7/8 (`reverse_int` unproved; the stored-invariant variant proves). `bits_real` is 3/5 (`is_power_of_two_int` and `next_power_of_two_u64` unproved, with a `context` runtime complaint). `core_real_proofs/slice_more.odin-prover` is blocked by the false-positive `is_disjoint` message on read-only `core:slice:equal`; do not migrate it before the accepted binary is checked.
- **Phase 6 not yet run.** The full `test/` suite has not been re-run after the counting-sort replacement and the new bytes folder. Wait for the accepted `./odin-prover`, then record the new full-run row in `HISTORY/PERFORMANCE.md`.
