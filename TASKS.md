# Tasks

Keep this list for open work. Add your name when you take a task and remove it when the relevant proofs pass, the false controls stay unproved, the Odin examples run and `make checks` passes. See [GUIDE.md](GUIDE.md) for the workflow. In a shared checkout, reread a file before editing it and preserve other changes.

## Correctness and self-verification

1. **Check types before proof search.** Resolve calls, conversions and overloads once per specialization. Check unused definitions and both arms of conditionals. Make symbolic execution and generated Odin examples consume the same decisions. Extend the [type checks](checks/guards/static_types/types.1prover) with unused bodies, untaken branches and cached results. Follow the [migration order](ARCHITECTURE.md#migration-order).
2. **Check aliases during replay.** [The example generator](code_of_clauses.odin) emits `true` for `is_disjoint`. Generate shared backing storage and evaluate the actual ranges. Reject a replay if a required precondition cannot be checked. Test slices in records, partially overlapping views and a write through a copied header.
3. **Prove `limits_of` unconditionally.** The [interval contract](1prover_formalisation/intervals.1prover) still picks up a finite-float condition. Track the fields read through `type` and `verifier.is_small`. Keep the condition on a control that actually reads a potentially nonfinite float. Run `make self` and check the isolated and combined runs.
4. **Cover the real binding lookup.** Port the [reduced reverse search](playground/small/env/a.odin) to `lookup_position` in [statements.odin](statements.odin). Verify that the result names the last matching binding, or is `-1` when none exists. Include the false control.
5. **Restore library verification.** In [the UTF-8 contracts](collections/core/unicode/utf8/utf8.1prover), prove the ASCII return, valid result widths and table bounds in `decode_rune_in_bytes`. Its caller `decode_rune_in_string` is blocked. Run `python3 -B checks/run.py ./1prover collections` against both library locations.

## Odin support

- Support [`any` and type assertions](playground/break_features/other/main.odin), including reassignment to a different dynamic type. Keep the false tag checks as controls.
- Parse the [three-part `#unroll` loop](playground/small/unroll/a.odin). Check `count` and `four` and refute `count_wrong`.
- Check calls that mutate a link passed from a heap node, as in `node.left = insert(node.left, key)`. Support `^^Node` and `^^int` with checked dereferences. Run [threaded cases c3–c5](playground/threaded/repro.sh).
- Identify the shape and separation conditions needed for the [red-black rotations](playground/redblack/repro.sh) in c6. Test a valid tree and an aliased counterexample. Generate shared nodes in native replay.
- For [threaded traversal](playground/threaded/repro.sh) c6–c9, specify which links are children and which are threads. Keep the nil-dereference controls. Isolate output through `core:fmt` so it does not prevent replay of a failing walk.
- Recheck [red-black case c7](playground/redblack/repro.sh). A bare proof declaration in Odin should yield a parse error at that declaration. The current diagnostic reports an unreadable contract target.

## Blaise

Run `python3 -B playground/blaise/check.py all` with the [Blaise checkout](playground/blaise/FRICTIONS.md) available. Keep the [five strict contracts](playground/blaise/blaise.1prover) as controls.

- In the [emitter contracts](playground/blaise/pending/emitter.1prover), establish the buffer offset bounds required by `bytes.buffer_write` in `emit`. Give the `i32` register and `int` length a common type in `gen_add`. Check the remaining emitter contracts against the [native assertions](playground/blaise/native.odin.in).
- In the [parser and tokenizer](playground/blaise/pending/open.1prover), handle `default_fatalf` with variadic `any` and a non-returning callback. Finish `statement_list` and keep JSON parseable on failure. Exercise the nested `get_token.skip_whitespace` contract.
- Remove the dependencies on trusted endian writes from `put_i32`. Recheck `next_rune` and `tokenizer_init` after the UTF-8 proofs pass.

## Rectangle proofs · Opus

- Finish the [integral proofs](playground/rectangles/integral.1prover). At a six-second work budget, `integral_is_unique`, `zero_has_integral_zero`, `zero_edge_is_zero`, `zero_contour_is_zero` and `table_of_the_gap` remained open. The [zero-function counterexample](playground/rectangles/model_gap.py) must fail certification.
- Require `is_contour_of` for claims about actual integrals. Keep algebraic identities available for arbitrary edge tables. Construct the partition required by [Cauchy cancellation](playground/rectangles/cauchy.1prover) from differentiability and discharge the regular-term and small-circle assumptions in [the residue results](playground/rectangles/sums.1prover). See the [source map](playground/rectangles/COVERAGE.md).
- Try the finite-sum induction hypothesis before expanding the edge formulas. Measure whether `combine_totals` is still needed. Run `python3 playground/rectangles/check.py` with both polarities of the controls.

## Proof language and trust

- Trace a clause through symbolic execution and the [solver query](solver.odin). Identify facts from the caller, proved lemmas and assumptions. Independently replay one transformation and reject a changed premise.
- Add checked existential witnesses, local bindings in proof blocks, explicit instantiation and rewriting by a proved equality. Test a midpoint witness and the rectangle sum induction.
- Exercise pure mathematical functions under quantifiers on collection predicates and tagged sums. Keep purity and termination obligations explicit for Odin callbacks.
- Warn about a circular specification such as `ensures result == f(x)` on `f` itself when it supplies no independent information.

## Proof coverage

Use [test/STATUS.md](test/STATUS.md) as a dated baseline. Reproduce each failure with the current binary before changing the proof.

- Stabilize `best_seating`, both heap versions of `extract_min`, `explore`, `algo3`, `compile` and `sort` in `verifythis_fm2012_LRS`. Use `-repeat` with fixed budgets and compare the same worker counts.
- Make [edit distance](test/toccata/edit_distance/FRICTIONS.md) insensitive to variable renaming. Check `distance` before and after the rename.
- Establish the missing rounding facts for [Dekker](test/boldo/dekker/dekker.odin) and [Malcolm](test/boldo/malcolm/malcolm.odin). For [the sieve](test/toccata/sieve/sieve.odin), prove the factor bound for composite integers.
- Run `-audit:mutations` over the Toccata examples. Separate equivalent edits from changed behaviour that the contracts miss. Add small original programs with independent native controls and extend coverage of Odin's `core:` packages.

## Engine and performance

- Move the remaining record, enum and unknown-type solver handles out of shared declarations. Measure setup time and retained memory before adding more arenas. Exercise cancellation and retry with one worker.
- Exclude handwritten invariants from training candidates when measuring discovery of missing invariants. Compare the learned schedule with the timing table alone.
- Track one second per 1,000 lines and a 20% reduction in source size against a named baseline. Retire duplicated rules and keep proof outcomes, conditions and diagnostics intact. Use the [measurement procedure](ARCHITECTURE.md#how-to-measure-progress).
