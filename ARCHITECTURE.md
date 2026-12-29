# Odin prover architecture decisions

28 December 2026

The smallest useful unit of verification is a source declaration with a contract. The user needs to know which obligations passed, which assumptions the proof uses and what to inspect when it fails. A faster search is useful only if those answers remain sound.

## Decisions in this build

### One verdict per declaration

Keep the source file, line and declared name together. Different packages can declare `max`. The suite previously lost results by indexing them only by name. A call into a procedure without a contract can fail inside that procedure. The diagnostic belongs to the calling theorem and must still identify the callee.

`results.odin` collects the proof dependencies before exposing a verdict. Each log entry knows the report row it belongs to. `report.odin` attaches its explanation to that row. Readers use the JSON rows directly and no longer have to parse the terminal table. Internally, the final conversion from a log entry to a message still parses text. The next step is to emit typed diagnostics at the point where each obligation fails and render the terminal and JSON views from those diagnostics.

`exit_status` decides the exit code for both views. The proof flag stays false on input errors, interrupted runs, example-only runs, trusted-only runs and unproved termination. Proof conditions remain attached to individual rows. An accepted assumption does not certify its implementation.

### Mutable recursive records

A field tagged `verif:"heap"` selects address identity for the enclosing record. The ordinary structural encoding is still useful for immutable inductive lists and trees. It cannot represent a back edge. For a tagged record, a pointer is nil or an address. Each field is a map keyed by that address. A write through a local or parameter updates the same map. Different pointers can have identical payloads. The verifier checks nil access in executable code.

[heap.odin](heap.odin) uses the existing environment, ghost variables and map stores. The entry and label environments capture the field maps for `old` and `at`. For example, `old(a.next).mark` reads the current mark at the original successor, while `old(a.next.mark)` reads its original mark. Inlined helpers return the changed maps. A contracted call or loop replaces every potentially modified map with a fresh one, so surviving facts need a frame condition or invariant. The effect calculation follows direct calls to a fixed point and rejects untracked indirect writes.

A child slice has an immutable base and length for each owner. All child slices of one node type share a cell map indexed by base plus index. Unequal owners do not imply disjoint slices. An executable index must be within its own header's length. Detached views, resizing and potentially overlapping standalone slice arguments with writes are outside this model.

For a finite set of live nodes, `heap_false_count(p.mark)` counts the locations with a false mark. The selector identifies the node type and field, so the count is independent of the current value of `p`. A store updates the count by the old Boolean indicator minus the new one. Writing true twice through aliases decreases it at most once. The starting count is an unknown natural and the resulting count is nonnegative because only live locations can be written. A recursive push decreases this rank even on a cyclic graph. A pop or swing needs a separate measure of the pending work.

The model assumes live, typed nodes and ordinary slice backing storage separate from the node records. It excludes allocation, deallocation, whole-record writes, storage reinterpretation and concurrent mutation. Recursive predicates over arbitrary links cannot rely on structural descent. The list and tree examples instead supply finite order witnesses in their preconditions. The graph examples prove termination, safe access and a marked root. Marking every reachable node and restoring every edge are separate properties. The [native graph test](playground/opus_codex/review/heap_graphs/main.odin) checks both for all 614,125 ordered three-node graphs with separate child arrays of length zero through three, allowing nil children, cycles and repeated edges.

[The heap checks](playground/opus_codex/review/check_heap.py) exercise aliases, overlapping slices, snapshots, calls and loops. They also change one store in each of three temporary copies of the gallery and require the affected proof to fail.

### Separate examples from proof search

A concrete execution can refute a specification. An arbitrary solver state can be unreachable, and a search budget can expire on a true proposition. Keep all three cases distinct. Example execution checks lengths before calling Odin’s allocator so that an overflow is reported at its originating statement.

The default float model is for finite error estimates. Index each error by both the exact and rounded results. Otherwise one exact operation can force the error of a different rounded operation to zero. Use `-ieee` for machine floating point, including exceptional values. Both proof and example code must switch together. The float mode is part of the proof cache key.

### Inspect arithmetic without changing solver mode

The product pass looks up existing absolute-value declarations. Constructing a real function during inspection sets `has_reals` and changes which integer facts and induction strategies are available to later checks. The regression test in `numbers_test.odin` checks both an integer-only query and an explicitly registered absolute value.

Expression evaluation and bound propagation share interval operations for nonnegative division and remainder. An unbounded upper endpoint stays open after division by a constant. For a negative dividend, Z3's modulo can exceed the dividend's magnitude, so the modulus alone bounds it. Odin's signed remainder follows the sign of the dividend.

### The scheduler owns the lifetime of a job

Each top-level theorem job leads a process group on Unix. Its subprocesses inherit that group, including competing searches. When a job ends, stop any unused speculative example process. On an interrupt, let workers return results, then stop the remaining groups. A fatal worker signal must return its tokens and exit without retrying the faulting instruction.

An interrupted run finalizes its available results through the dependency checks. Pending obligations stay unproved. It must not publish incomplete certificates.

The distinction matters for reproducing the runs in [the debugger notes](test/DEBUGGER.md). The Unix worker timers measure processor time. The aggregate `-budget` check in `queue.odin` adds elapsed time from running attempts to the time already charged by `note_work`. Parallel attempts spend the budget concurrently. Load can therefore change a verdict even with `-timeout` disabled. The separate wall deadline covers the proof phase, including waiting for a worker slot, followed by cleanup.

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

The 28 December recheck used a single solver slot per unit and ran up to four units concurrently. The final unit times sum to 1,336.62 seconds over 28,030 lines, or 47.7 seconds per 1,000 lines. These times overlap and include 15 replacement runs. They cannot establish end-to-end throughput. Of the original declarations, 89 gained proofs and every retained proof still passed. The two-sum rewrite retired the proved comparator `pair_less`. All 15 new declarations proved.

The 29 December heap audit retained every previous proof after rerunning interrupted and budget-sensitive units. All eight previously unchecked declarations outside the negative controls now prove. The same heap model also settled two dependent graph proofs. Four additional proofs outside the affected packages passed in this run. The whole-suite unit times sum to 1,435.90 seconds over 28,090 lines. The suite-wide speed goal remains open.

The five heap packages together contain 478 lines counted by the prover. Running the packages sequentially with `-all -no-cache -jobs:2 -budget:5000 -timeout:240 -json` took 0.3511, 0.3244 and 0.3236 seconds including process startup. The median is 0.68 seconds per 1,000 lines on this focused workload. All twelve results also held with `-without:examples,lemmas`.

The [collections and sequence recheck](test/STATUS.md) retained the earlier proofs after whole-unit reruns. Twenty-three existing declarations gained proofs and three new induction lemmas proved. The eight changed sequence packages have 44 unconditional proofs. The 235 final unit times sum to 1,345.17 seconds over 28,151 lines. This total includes overlapping runs. Timing and the number of counterexamples vary with load.

The engine and its tests now have 32,350 physical lines on the same measurement basis, 6,891 above the size goal. The next reductions should remove duplicate implementations of language semantics and proof reporting, with regression cases for each removed path.
