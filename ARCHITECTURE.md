# Odin prover architecture decisions

28 December 2026

The smallest useful unit of verification is a source declaration with a contract. The user needs to know which obligations passed, which assumptions the proof uses and what to inspect when it fails. A faster search is useful only if those answers remain sound.

## Decisions in this build

### One verdict per declaration

Keep the source file, line and declared name together. Different packages can declare `max`. The suite previously lost results by indexing them only by name. A call into a procedure without a contract can fail inside that procedure. The diagnostic belongs to the calling theorem and must still identify the callee.

`results.odin` collects the proof dependencies before exposing a verdict. Each log entry knows the report row it belongs to. `report.odin` attaches its explanation to that row. Readers use the JSON rows directly and no longer have to parse the terminal table. Internally, the final conversion from a log entry to a message still parses text. The next step is to emit typed diagnostics at the point where each obligation fails and render the terminal and JSON views from those diagnostics.

`exit_status` decides the exit code for both views. The proof flag stays false on input errors, interrupted runs, example-only runs, trusted-only runs and unproved termination. Proof conditions remain attached to individual rows. An accepted assumption does not certify its implementation.

### Separate examples from proof search

A concrete execution can refute a specification. An arbitrary solver state can be unreachable, and a search budget can expire on a true proposition. Keep all three cases distinct. Example execution checks lengths before calling Odin’s allocator so that an overflow is reported at its originating statement.

The default float model is for finite error estimates. Index each error by both the exact and rounded results. Otherwise one exact operation can force the error of a different rounded operation to zero. Use `-ieee` for machine floating point, including exceptional values. Both proof and example code must switch together. The float mode is part of the proof cache key.

### The scheduler owns the lifetime of a job

Each top-level theorem job leads a process group on Unix. Its subprocesses inherit that group, including competing searches. When a job ends, stop any unused speculative example process. On an interrupt, let workers return results, then stop the remaining groups. A fatal worker signal must return its tokens and exit without retrying the faulting instruction.

An interrupted run finalizes its available results through the dependency checks. Pending obligations stay unproved. It must not publish incomplete certificates. A work budget limits a full search. The wall deadline covers the proof phase, including waiting for a worker slot, followed by cleanup. The implementation still needs a portable end-to-end deadline for input loading and optional tools.

## How to measure progress

1. Run `make release`, then `python3 test/verdicts.py --dump /tmp/odin-results.json --write`. This runs the test units independently with one solver slot each. Compare by source location and name. Separate imports and inferred lemmas from the declared inventory. A timeout, empty output, missing reason, lost declaration or proved negative control must fail the audit.
2. Run `make wrong` in the three modes and the scripts in `playground/opus_codex/review` for reporting, IEEE arithmetic, kernel, collections and Mistral’s regression cases. Run `sh odin-prover_formalisation/check.sh ./odin-prover`. Preserve the exact trusted inventory when comparing results.
3. For throughput, measure release builds with `-no-cache -jobs:4` on an idle machine. Report wall time, source lines, proofs, assumptions and unresolved checks together. Use the same budget, examples and machine for comparisons. Report warm incremental performance separately. A smaller budget that loses proofs is a change in coverage.
4. Count physical lines in the root Odin package, `running/*.odin` and `z3/*.odin`. The handoff baseline is 31,824 lines. A 20% reduction requires at most 25,459. Exclude generated reports and external library code from this comparison. Removing comments, moving code to other folders or packing statements onto one line does not count.

## Refactoring order

| Area | Shared implementation to build | Acceptance check |
|---|---|---|
| Proof and example expressions | Define operator domain, checkedness, rounding and comparison semantics once. Keep the symbolic and native renderers separate. | Differential tests for signed zero, NaN, mixed-width integers, overflow and narrowing. |
| Value representation | Reuse a single type-directed traversal for scalar, slice, array and record fields. Keep storage equality distinct from language equality. | Alias and record guards, including unsupported escape and write cases. |
| Search | Own a running attempt, token and process together. A pause, failure or cancellation releases the token exactly once. | Repeated single-slot sweeps and interruption tests with no stranded workers. |
| Diagnostics | Store each obligation, source span and witness as a structured result before formatting it. | The CLI and JSON agree for duplicate names, inlined calls, dependencies and partial runs. |

Keep search heuristics outside the logical rules. Invariant guesses, learned schedules, prior runs and example generators can suggest an obligation or a strategy. Only the checked proof and its validated dependencies can establish it.

## Current measurements

The initial whole-tree run took 1,143.19 seconds for 27,912 lines on the shared machine, or about 41 seconds per 1,000 lines. It reused 224 cached results. This is a historical measurement under load. It is unsuitable as an isolated speed comparison.

The engine now has 31,885 physical lines on the same measurement basis. The suite auditor went from 329 lines to 243 after removing its duplicate parser for terminal output. The engine is still 6,426 lines above its size goal. Deduplicating text alone would miss the architectural work. The next reductions should remove duplicate implementations of language semantics and proof reporting, with regression cases for each removed path.
