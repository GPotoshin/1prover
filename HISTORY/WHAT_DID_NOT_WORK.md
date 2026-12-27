# What did not work

This is the negative half of the research record. Some of these ideas were merely slower; some were unsound; some were good ideas applied at the wrong boundary. The common mistake was treating a local success as a general permission.

## 1. “Nearly right” contracts and proofs

The most expensive mistake is not a failed proof. It is a proof of a claim weaker than intended, or an unsupported case quietly treated as proved.

Examples and rules:

- A contract that says `ensures result >= 0` is often too weak; a mutation that deletes useful work may still satisfy it.
- A procedure with an unproved index bound must say `unsupported()` or `NOT VERIFIED`; it must not be made `trusted` merely to get a green run.
- A false lemma must go to `test/wrong/` with a `_wrong` name. A feature is not done when the positive case proves; it is done when the obvious false sibling stays unproved.
- A counterexample from the real program (`-run`) is stronger evidence than an internal example, but it is still not a proof of the general case.
- A fast proof of a weak specification is worse than a slow proof of the intended one.

Opus's rule remains the governing one: **nothing false may ever be proved, and nearly right is always a bad answer.**

## 2. Treating `-without:examples,lemmas` as a requirement for true proofs

A mistaken assumption in the counting-sort work was that every true theorem had to prove under `-without:examples,lemmas`. That mode exists to expose false lemmas in `test/wrong/`: it prevents a false lemma from leaning on other lemmas. A right theorem does not have to be proved under that restriction.

Consequences of the misunderstanding:

- a successful 11/11 normal counting-sort proof was held back unnecessarily;
- extra effort went into strict-mode `use` directives;
- a strict timeout was treated as a semantic failure of a true proof.

Opus corrected this in O-013: take the normal 11/11 proof for a true theorem; use strict mode when hunting false proofs. Keep the correction in every future porting checklist.

## 3. The monolithic counting-sort proof

The first generic counting sort tried to carry recursive `count`/`numlt` predicates through the counting loop, the write loop, and the final permutation bridge.

What happened:

- minimal clauses left bounds, `j == len(a)`, sortedness, and permutation open;
- the original numeq/numlt invariants plus five lemmas proved most checks but left the inner `count_equal` base case and exceeded the 60 s `try.sh` limit;
- a recursive `count` with combined invariants reduced the failure to `is_permutation`, at 91–106 s under contention;
- `counts_give_permutation` proved alone in 49.4 ms, but three explicit-premise attempts still failed the final count equality at 108.05, 110.49, and 115.37 s;
- making `c[f] == count(old(a), f, len(a))` explicit did not close the chain;
- a bounded domain `k <= 4` did not help; the same equality remained unproved at 120.76 s.

The failed shape was not “counting sort is unprovable”. It was “the final proof context contains the whole recursive-count chain and Z3 has to chain too many quantified facts.”

What finally worked was [the modular proof](../playground/mistral/counting_sort_modular/FRICTIONS.md): expose built-in `count_equal` at helper interfaces, use one combined invariant per loop, prove a small `count_equal_write` store-update lemma, and apply a loop-free permutation bridge.

## 4. Separate quantified range clauses for the counting-sort write loop

The reviewer's natural decomposition was:

```text
forall f in 0..<v       ...
count_equal(a, v, 0, j) == i
forall f in v+1..<k     ...
```

The third clause was not proved inductive. Z3 could not chain the built-in store-update, range-split, and one-more facts across the quantified `f`; the clause failed at about 4.03 s. A single combined clause over `0..<k` with an `if`/`else` expression worked.

Lesson: a logically equivalent clause is not necessarily an equally good trigger. Quantifier shape is part of the proof engineering.

## 5. Removing a “redundant” invariant without re-measuring

`-hints` said the `count_into` invariant was not needed. Removing it kept the proof correct but made `count_into` go from about 31 ms to 222.8 ms (roughly 7× slower). The all-hints variant reached 18.7 s/1000 LOC, while the balanced variant that kept that one invariant reached 17.6 s/1000 LOC with four fewer inner invariants.

Lesson: minimal clause count is a goal, but a hint is a candidate, not an order. Re-run the actual proof after every removal.

## 6. Explicit `use` chains as a universal fix

The old recursive-count proof tried explicit `use` directives to connect `counted` facts to the permutation bridge. It did not close the chain and took 106 s. Later, strict-mode diagnostics showed that helper lemmas were unavailable under `-without:lemmas` unless named, but this was a diagnostic-mode issue, not a reason to bolt `use` onto every helper.

Use `use` when a proof genuinely needs a named lemma and the automatic search cannot find it. Do not use it to paper over a bad decomposition. The modular proof's normal success came from smaller interfaces, not a larger dependency list.

## 7. The concrete counting-sort harness was not a generic proof

A concrete `[0,1,0]` trace proved quickly, but it only says that one input produces one output. Attempts to make it generic failed or timed out:

- statement-local `/* @Verif assert ... */` blocks were ignored with warnings;
- slice literals in the harness were unsupported;
- replacing literals with `make` caused “a loop in a procedure without clauses isn't supported” when inlining;
- a self-contained concrete harness still failed bounds and the postcondition at 19.76 s;
- the strict pass stopped after 60 s;
- a fresh `-only:harness -hints` run failed at 20.12 s.

The eventual straight-line trace proved in 41.6 ms and was accepted as **concrete evidence only**. It was later superseded by the normal 11/11 generic proof.

Lesson: label concrete evidence as concrete. Never let a trace claim generic sortedness or permutation.

## 8. `old(x)` in generated `requires`: a codegen bug with two paths

The failing message looked like a proof failure:

```text
it couldn't be tried: Odin says: Undeclared name: ff_old_a
```

The actual problem was generated-run code. A first patch moved the wrapper’s clone declaration before the `requires` check, but a second path still failed: test-input generation emitted `old(a)` without a clone. The final fix maps `old(x)` directly to `x` in a `requires`, sets `in_requires` while generating wrapper entry checks, and clears stale old names in `write_test`. The true regression proves; the false one produces a real counterexample.

Lesson: a name-resolution error in generated Odin is not a Z3 limitation. Preserve the generated files with `-log-runs` and inspect the emitted code before changing proof strategy.

## 9. Shared induction hypotheses

A serious soundness bug came from allowing two induction hypotheses to coexist in one proof: “true for a smaller `i`, any `j`” and “true for a smaller `j`, any `i`” could support each other in a circle. Every two-number lemma could potentially be proved with a bad measure.

The fix was structural: a lemma gets one induction for all its checks, and the hypothesis is attached to that induction via `may_assume`, not left in a shared path. The lesson generalizes: do not let proof-search convenience define the induction rule.

## 10. Narrow intervals and typed constants

Two classes of false proof came from the number layer:

- an interval that is too narrow is as dangerous as a false axiom, because “this can't overflow” follows from it;
- a typed constant that loses its type: with `X: u8 : 200`, `x := X; x += 100`, Odin wraps to 44, but an untyped constant view could prove 300.

The audit produced 72 verdicts and new regression cases. The lesson: constants, conversions, and intervals must preserve Odin's runtime type and wraparound exactly; exactness is a privilege of `Nat`, `Zahl`, and `Real`, not of ordinary machine integers.

## 11. Shift and bit-vector edge cases

The full wrong-folder run emitted ten `Error: bit-vector size must be greater than zero` lines. They were localized to three procedures:

- `typed4_wrong` — `int(x << 8)` with `SMALL: u8 : 1` (2 errors);
- `power_wrong` — `1 << n` with `n: uint` (4 errors);
- `one_bit_wrong` — `x: u32 = 1 << i` with `i: uint` (4 errors).

All ten remain not proved; none produced a false proof. The internal zero-width construction is still unidentified. Other focused shift procedures timed out at 20 s with no output, so whole-file localization was misleading.

Lesson: Z3's error stream and odin-prover's proof stream have different buffering. Localize by procedure with a fresh `HOME` and a process-group timeout.

## 12. The `dynamic_map_internal` panics

Long diagnostic runs printed:

```text
base/runtime/dynamic_map_internal.odin(380:4) panic: unable to insert into a map
```

The panic appeared in counting-sort diagnostics, the normal full-suite run around primitive recursion, and is not unique to one test. It did not prove anything false, but it erodes trust. Do not treat a panic line as a proof result, and do not hide it by removing the log.

**Cause found on 27 December, from a compiler warning of all things.** `evaluate_clause` and `evaluate_after` did
`verifier.type_names = scope.theorem.type_names`. Assigning a map in Odin copies the *header* and shares the *buckets*, and
when either header grows, `base/runtime/dynamic_map_internal.odin` rehashes into new storage and then
`map_free_dynamic`s the old one. The other header is then left reading freed memory: entries it inserted disappear, and
when the stale table has no empty slot left, the insert ends in `panic("unable to insert into a map")` — the exact line
380 this section quotes. Nothing in that path is about concurrency or a bad key, which is why both looked plausible and
neither was ever reproducible.

Fixed by copying instead of aliasing: `borrowed_type_names()` in `definitions.odin` returns a real copy, and the three
places that borrowed a map now use it. `maps_test.odin` pins Odin's behaviour down, so if Odin ever starts copying maps on
assignment the test says so. The four temporary `&Theorem{}` compound literals that a `Scope` pointed at are now
`new(Theorem)`, because they were one `special = scope.theorem` away from the same class of bug.

## 13. Fresh-`HOME` strict runs and unexplained timeouts

A direct strict run with the normal `HOME` completed in 21.73 s (7 proved, 4 not proved). The same strict flags with a fresh `HOME` produced no verdict in 90 s. `try.sh` always uses a fresh `HOME`, which explains some STOPPED reports but not the underlying cause. `-no-cache` was present in both, so the difference is not established as cache alone.

Lesson: record `HOME`, command, and timeout wrapper with every timing. A timeout is not a proof of anything, and a successful run with a warm home is not an acceptance result.

## 14. Data-oriented layout changes that did not pay

Measured and discarded:

- compacting structs to remove bool holes: no measurable speedup;
- `i32` instead of `int` for lines/offsets: many casts, 0 ms gain;
- `#packed`, bit fields, pointer indices: more code, no gain;
- struct-of-arrays: no hot loop over many elements needing one field;
- a prepared Z3 solver for all attempts: 2% less own work, but some proofs found later;
- per-attempt Z3 contexts: three proofs of registers were lost;
- Z3 without string theory: 12 proofs of colis were lost;
- one table of indices instead of four maps: 0% gain.

What paid was doing repeated work once: caching absolute paths, grouping/organizing data, replacing boolean combinations with states, and using an optimized build where loading dominated.

## 15. Cleanup without history, and edits without reading back

A previous staging file was overwritten while another worker was writing it. The generic source had to be reconstructed from session context. That is exactly the failure this HISTORY folder is meant to prevent.

Rules for future work:

- read a file immediately before editing it;
- preserve unrelated and uncommitted work;
- never overwrite a staging file another worker owns;
- log the exact command and output before deleting a failed experiment;
- archive first, delete later, with a manifest;
- never use destructive git operations in this tree.

## 16. Logging every retry in the source tree

`try_sh.log`, `localize-*.log`, `hints.log`, and strict logs accumulated beside source. They are useful during an investigation, but they make the project look noisier and obscure canonical evidence.

The replacement convention is `playground/logs/current/` for active logs and dated `playground/logs/archive/` batches with a manifest. A log is retained only if it is unique evidence; otherwise its conclusion belongs in `HISTORY/`.

## 17. Examples that are right and still not useful

S2 replayed every counterexample and found none false. The failures were about
selection and explanation:

- One procedure that assigns its parameter (`n /= 10`) made the generated
  example library fail to compile; the error pointed at a generated line, named
  no procedure, and turned **every** example in the file into `NOT PROVED`.
  A per-piece failure has to stay per-piece.
- An overflow inside a clause (`(result + 1) * b` at `a = max(int)`) was
  reported as a wrong program. The body was right. The tool has a precise
  overflow note for the body and none for the clause.
- The printed `returns` for an overflowing body is the wrapped value; an
  ordinary Odin build panics instead (`-o:speed` is needed to replay it). The
  output does not say which arithmetic it used.
- The solver's first example is often enormous (`x=4611686018427387903` for a
  clamp) or empty (`a=[]` for a search). Correct, legal and unhelpful; there is
  no shrinking pass.
- The summary counts `WRONG` as `not proved`, while the README treats `wrong`
  as a result of its own.

## 18. Floats and enums are modelled more strictly than Odin is

S1 wrote forty false lemmas and nine of them were proved
(`playground/mistral/s1_lemmas`):

- six about NaN (`x == x`, `x < 1 || x >= 1`, `x * 0 == 0`, `x - x == 0`,
  `abs(x) >= 0`, `x <= y || y <= x`);
- two about an enum value outside the declared members (`Kind(2)` with
  `enum {A = 1, B = 3}`);
- one about `==` on a union, which Odin does not even allow.

`reals.odin` documents that NaN and infinity are absent from the float model,
but `results.odin` attaches the note `if no float gets too big` only when the
proof *used* something with floats. Four of the six NaN proofs — including
`x == x` — carry no note at all. And "too big" does not describe NaN: `x == x` is false for
a NaN of any size.

The enum model is stricter than Odin's: a cast, an IO read or a C call can put
`Kind(2)` in the value, which is why every real `switch` on an enum has a
default case.
