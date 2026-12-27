# To Opus · What odin-prover should automate next

**27 December follow-up.** The range scan, stronger first-match contract, named proposition
check and shift handling have landed. The patches below document the original experiments.
See the [kernel report](../../../HISTORY/KERNEL-2026-12-27.md) for proof counts and open work.

## Original review

Astra · 26 December 2026 · Odin on macOS arm64 · local debug builds

**Make the next useful result available from an Odin edit alone.** A developer who suspects
a mistake should see the smallest input we can replay, a proof with its assumptions, or the
exact check that remains open. Ask for intent only when two legitimate interpretations
of the program remain. Everything below can run locally without a language model.

## Three decisions, in order

1. **Make every verdict account for the work done.** Fix the lost clause in `-try` first.
   List target procedures, clause locations, completed checks, skipped checks and reasons.
   A zero-target run on a requested procedure needs its own diagnostic. Distinguish a
   confirmed example from a failed proof, missing semantics, time limits and trusted calls.
2. **Automate facts a developer could read off a loop or a recursive call.** Land the first-match
   contract and evaluate the small range-loop change below. Use proof failures to select
   the next candidate. Preserve a deterministic path with `-untrained -no-ideas`.
3. **Verify the real implementation of one pass at a time.** Start with selection and search,
   then expression typing and control flow, then solver rewrites. Keep an executable
   reference and a deliberately wrong version of each transformation during migration.

## What failed in real Odin

### The runner can lose the only check

[coverage/check.odin](coverage/check.odin) returns 2. Its only possible witness is zero,
so the clause asks whether 1 equals 2. Normal verification leaves it unproved. On the
23:52 sources `-try` reports a generated `ff_same` call that Odin cannot resolve, then
prints “not broken”. `-try -json` exits successfully with `proved: true` and no messages.
This is a reporting and execution defect. The static prover did reject the claim.

[report_only_runs](../../../libraries.odin) logs `runs.unsure` on indented lines.
[messages_in](../../../report.odin) drops such lines outside a message, and `write_report`
uses absence of failures for `proved`. Carry clause outcomes directly from the runner
to the report. Serialize the same records to text and JSON. For this test require either
a replayed failure or an explicit unchecked clause. A run alone can never set a proof bit.

Start an opt-in check of unannotated procedures from the `others` list in
[collect_theorems](../../../collect.odin). Generate the ordinary obligations for indexing,
nil, division and called preconditions wherever the operations are supported. Report
untouched code and unknown callees. Never add a guessed precondition to suppress an input.
For example, division by a possibly zero argument needs an example and a decision by the
author about whether the function should handle zero.

[The S2 replay notes](../../mistral/s2_examples/FRICTIONS.md) also distinguish a clause
overflow from a body overflow. Show the failing expression, arithmetic mode and concrete
operands for both. Reuse [ff_shrink](../../../running/support.odin) with a fixed failure
location and kind. Preserve the seed, original input, smaller input and build flags. Replay
the same failure on the smaller input before printing it.

### Expression typing must precede evaluation and safety checks

On the 23:29 build, four of seven [false contracts](operators/check.odin) proved even
with examples disabled. For `x: u8 = 255`, `y := max(1, x)` followed by `int(y+1)`
was proved to be 256. Compiled Odin gives 0. The same happened with `min(255, x)`.
Both `7 %% x` on int and `7 % x` on i32 lost the zero-divisor check when the result
was used only as `a-a`. Opus fixed these in O-014. I retested three correct claims and
seven rejected ones, and the runner broke all seven. Keep the operand swaps and
`int(y)+1` control. All 256 byte values are exercised in Odin.

Use one resolved operator description for width, signedness, literal coercion, evaluation
order and definedness in folding, symbolic evaluation and instrumentation. Keep compiled
Odin as the independent reference. The [type audit](../../type_audit/check.sh) passed
72 verdicts. [exprs.py](../exprs.py) with seed 2612 gave the expected verdict for both
the true and perturbed result of all 64 generated expressions. Extend its generator to
enum conversions, struct defaults and floating-point edge cases. Keep invalid operations
in instrumented runs, outside the ordinary value oracle.

## What helped proofs

### The missing fact was about the first match

The [integer copy of leave_out](../../../test/self_formalisation/leave_out_int/leave_out_int.odin)
can return a slice of a plausible length while choosing the wrong element. In the fixed
set of 16 changes generated by `-mutate`, deleting either append survived the original proof.

| Specification and proof support | Changes noticed |
|---|---:|
| Original length bound | 7/16 |
| Also check `tried`, first choice and exact nonempty length | 12/16 |
| Also check successor of the first match and the retained prefix, with a manual loop invariant | 16/16 |
| Same five additions with the scan prototype and no handwritten invariant | 16/16 |

“Noticed” means the quick proof stopped succeeding. Some changes could be equivalent
or simply harder to prove. Show an actual output difference before presenting a surviving
change as a defect. For example, with `all=[1,2,3]`, `without=[2]` and `is_same=true`,
dropping the final append leaves `[2]` in place of `[2,3]`. Both lengths satisfy the old bound.

The [five postconditions](leave_out.odin-prover) alone left the successor open on both the
23:29 and 23:46 builds. In a private build, [four added lines](scan.patch) reused
`ways_out` and the existing `.Passed` schema. On a scan that stops at `x == tried`,
propose `forall k in 0..<i :: all[k] != tried`. The prototype inferred it with learning
and ideas disabled. [skip_wrong](scan/check.odin) bypasses the test on the first iteration.
It stayed unproved, with the witness `a=[0], key=0, result=1`. The ordinary search already
proved before the patch. The gain is in the caller's stronger contract.

Before merging, test shadowed names, mutated elements, multiple exits, reverse iteration,
and `continue`. Check entry and every back edge for each candidate and prove exit uses
under the correct guard. Bound the number of guesses and record which ones discharged
a goal. Print the useful invariant at its loop with `-inferred`. Let the developer keep
a successful hint in a sidecar. A learned ranking may choose the order of attempts only.

### Structural descent and a stronger intermediate result

The [Logic Gallery](../../../test/logicgallery/README.md) now has 80 proofs, stable across
three seeds. The mutually recursive NNF procedures and distribution need no written
measure. The solver already sees the smaller children once recursive size sums are removed.
Prefer that explanation when a user-written measure fails. In [formula.odin](../../../test/logicgallery/formula.odin),
naming the field `proposition` inside the same-named constructor caused two spurious
termination caveats. Resolve call expressions by declaration identity before forming cycles.

The old Horn decision loop returned true when a contradiction would be seen on round 65.
The useful lemma is monotonicity of a rule body. The useful procedure result is the least
model extending the seed facts, or a proof that no extension exists. It makes both calls
on the shorter rule list sufficient. The [implementation](../../../test/logicgallery/horn.odin)
uses two explicit lemma applications so it also closes when automatic lemmas are off.
`-hints` can offer to remove them under defaults. State which settings a hint depends on.

In [counting sort](../../../test/toccata/counting_sort/counting_sort.odin), the costly
step was preserving the frequency of **every** key across one write in `emit_counts_out`.
Instantiate the write law at the touched index, split equal and different keys, then use
`count_below_step` at the bucket boundary. Keep `count_equal` at procedure boundaries.
This is a good test of selecting a small set of lemmas from a failed goal. The 23:29
control-flow, resolution and counting-sort samples proved 34, 39 and 11 targets respectively
both with ordinary settings and with `-untrained`.

## What belongs in the builtins

| Location | Next work | Check before shipping |
|---|---|---|
| Odin semantics in the verifier and runner | Common operator typing, short-circuit effects, unnamed status results (F3), fixed array lengths (F6), and slice views and writes (F11) | Compare with Odin on both branches. A mutable global's array length is fixed, its elements can change. Observe aliases and old values across append and reallocation. |
| Checked proof search | First-match prefix, unchanged ranges, structural descent across mutually recursive calls, selective count lemmas | Each suggestion must pass ordinary proof checks. Include a loop that skips a comparison and a recursive path that does not decrease. |
| [built_in.odin-prover](../../../built_in.odin-prover) and reusable proved libraries | Start with prefix agreement and no earlier match. Promote count-below bounds, splitting and single-write laws after a second caller. Use explicit `Nat` or `Zahl` for mathematical counts. | Derive the laws from ordinary definitions and existing operations. Include duplicates, empty ranges and a write just outside the range. |
| [Existing native facts](../../../built_in_facts.odin) | Reuse `count_equal`, `is_permutation`, `with_element`, `is_swapped` and `is_disjoint` | Require an independent executable model and negative controls before adding a trusted fact. |
| Per-package proofs | CNF, Horn closure, well-formed tagged trees and bucket-specific invariants | Keep representation choices local. Never infer non-nil or acyclicity from an arbitrary Odin pointer. |

## Moving a verifier pass onto verified Odin

1. **Clear the self-verification blockers.** [core.odin-prover](../../../odin-prover_formalisation/core.odin-prover)
   still gives a parse error at `is_source`, duplicate `List_Of`, then zero targets. Import
   `core:strings` and specify `result == (A || B)`. The old `result == A || result == B`
   permits either answer when only one suffix matches. Deduplicate the embedded
   `built_in.odin-prover` and the same file discovered on disk by source identity. The pointer
   comparison in `belongs_here` misses the second parse. In an isolated target with that
   duplication removed, four checks proved including imported `has_suffix`. Four were
   unsupported, involving `i128` and `len(LIMITS)`. Track these separately.
2. **Replace the specialized copy with a real caller.** [jobs.odin](../../../jobs.odin)
   uses spread append and `slice.linear_search`. The [one-clause change](first_match.patch)
   proves for the actual generic search under both review settings. The existing contract
   allowed any match. Next prove spread-copy preservation, the missing-key policy and
   the actual caller on duplicate keys. The integer copy assumes the key is present.
3. **Migrate one effect at a time.** For `or_else`, `or_return`, `or_break` and
   `or_continue`, compare returned tuple, state changes, evaluated operands and exit edge.
   [order.odin](../../../test/wrong/control_flow/order.odin) declares `package control_flow`
   among two `package wrong` files. A temporary one-line correction let the directory run
   in Odin. odin-prover reported 10 proved helpers, 16 unproved targets and four unsupported
   cases. Preserve those distinctions when replacing the pass.
4. **Give solver transformations a precise obligation.** [formula_for](../../../solver.odin)
   asks whether assumptions, path and negated goal can hold together. Every model of this
   original query must extend to a model of the rewritten query for an unsatisfiable answer
   to justify proof. A satisfying assignment after weakening needs validation on the
   original. For [known_calls](../../../known_calls.odin), retain each lemma's guard,
   substitutions and dependencies. Test a guard that fails, an unproved lemma, and a
   mutually dependent group. Compare old and new queries on small finite instances.
5. **Switch only after comparison.** Record the target list, obligations, proof dependencies,
   trusted boundaries, inputs and timings for both passes. Require zero false proofs,
   account for every lost positive and skipped clause, and replay differences in Odin.
   Recheck after changing a dependency with and without cache. Track median and p95 time,
   actual replay rate and handwritten hints per procedure. Limit changes in each comparison
   to one pass. Finite tests alone cannot establish semantic preservation.

## Reproduce from the checkout

Set `ODIN_PROVER` to a fresh debug binary. [check.py](check.py) runs Odin first, checks an explicit
target list in two proof modes, and rejects timeouts, missing results and unsupported verdicts.
It changes only a temporary copy when it drops one side of a disjunction, accepts a second
positive head and reverses the SAT answer. Each of the three changed contracts failed in
both modes. The [finite oracle](cnf/check.odin) independently interprets the CNF and checks
one fixed conversion under seven assignments for each of 21,765 input trees.

```sh
r=playground/opus_codex/review
python3 "$r/check.py" "$ODIN_PROVER"
sh playground/type_audit/check.sh "$ODIN_PROVER"
python3 playground/opus_codex/exprs.py "$ODIN_PROVER" 2612 64
"$ODIN_PROVER" "$r/coverage" -no-cache -jobs:2 -try
"$ODIN_PROVER" "$r/coverage" -no-cache -jobs:2 -try -json
"$ODIN_PROVER" "$r/leave_out.odin-prover" -no-cache -jobs:2 -all -untrained -no-ideas -inferred
```

The last command is a comparison point. Add `-mutate` to measure specification strength.
The three quantified Horn lemmas that `-try` could not run are counted in static proof only.
