# What worked

This is the positive half of the research record. It describes techniques that survived real proofs, not ideas that merely looked promising.

## 1. Ordinary Odin with clauses, not a separate specification language

The central bet was correct: annotate real Odin procedures with `requires`, `ensures`, and loop `invariant`s, then verify the same code that runs in tests. A sidecar `.odin-prover` form is useful when the implementation should remain untouched, for core-library proofs or for contracts that must survive code movement.

What made this practical:

- one syntax for executable code and specification;
- single-line `// @Verif` and multiline `/* @Verif ... */` comments;
- predicates and lemmas in the same clause language;
- `old(x)`, `at(x, label)`, `Nat`, `Zahl`, and exact `Real` available where needed;
- Odin's actual control flow, types, and arithmetic, including wraparound.

Do not split into a second specification language unless an external constraint makes it unavoidable. The low-friction path is the project's main advantage.

## 2. Automatic checks that users would otherwise forget

The verifier checks without handwritten clauses:

- every index is inside its slice or array;
- no division by zero;
- no `int` operation that silently wraps when the spec expects mathematical integers;
- every called procedure's `requires`;
- loop and recursion termination, or an explicit "if it terminates";
- `unreachable()` and `panic()` are not reached.

This is high leverage. Bounds and overflow obligations are exactly where hand-written specifications are usually incomplete. Keep them automatic and keep the failure messages tied to the source line.

## 3. Counterexamples and real-Odin runs

A failed proof is useful only when it identifies a concrete input and the path that breaks. The project repeatedly benefited from:

- concrete values in `WRONG` messages;
- a distinction between `WRONG`, `NOT PROVED`, and `UNKNOWN`;
- suggesting a sufficient bound or missing invariant;
- `-run` replaying the counterexample in real Odin;
- `-try` fuzzing the executable code;
- runtime `assert`s in examples.

The `-try` runner found real bugs in deliberately imperfect algorithms, while formal proof caught cases that random runs missed (for example, binary-search overflow). Use both; do not substitute one for the other.

## 4. Minimal clauses, then hints

The project's comparative advantage over Why3 is fewer helper clauses. On 21 counted ports odin-prover used 115 helper clauses against Why3's 196; for the five newest ports, 8 against 77. The best proofs usually have a small number of high-value invariants, not a large library of lemmas.

Operational rules that worked:

1. Write the smallest contract that states the intended result.
2. Let automatic invariant guessing try first.
3. Add one invariant only when the failure names a real missing fact.
4. Run `-hints`; remove what is not needed.
5. Re-run after removal; fewer clauses occasionally make a proof slower, so measure.

The counting-sort work produced a concrete warning: `-hints` said the `count_into` invariant was unnecessary, but removing it made `count_into` roughly seven times slower (about 31 ms to 223 ms). Minimal clause count is a goal, not permission to ignore measurements.

## 5. Invariant guessing, unrolling, and one general induction

The proof-search techniques that repeatedly paid off were:

- guessed loop invariants from the postcondition, loop header, monotonicity, and scan position;
- unrolling loops with small known trip counts;
- one general induction over whatever the `decreases` measures (number, pointer, length, lexicographic tuple);
- recursive-set induction for reachability-style predicates that do not shrink structurally;
- witnesses for existential goals;
- lemma discovery from small calculated terms;
- automatic lemmas from above in the proof order.

The important architectural lesson is that these are search strategies, not user-visible proof scripts. A user should see the missing fact, not the internal sequence of Z3 attempts.

## 6. Small, decomposed proofs beat one monolithic proof

The generic counting-sort proof initially tried to carry a recursive `count` predicate through the counting loop, write loop, and final permutation bridge. It reached all checks except `is_permutation` and ran for 91–106 seconds under contention. Explicit bridge premises, `use` directives, and a bounded `k <= 4` domain all failed to close the chain.

The modular strategy worked:

- `count_into` exposes built-in `count_equal` facts;
- `emit_counts` and `emit_counts_out` expose sortedness and count agreement;
- loop-free wrappers apply `counts_give_permutation`;
- one combined `count_equal` invariant per write loop is easier for Z3 than separate quantified range clauses;
- a small `count_equal_write` lemma packages the store-update step that Z3 would not chain;
- a recursive `count_below` predicate appears only inside invariants to recover the missing total-count fact.

Result: **11/11 normal proofs**, including both full generic contracts, 217 lines, about 7.3–7.5 s of work. The boundary must be chosen so each helper has a small interface, not merely to make the file shorter.

## 7. Tests before implementation, and false siblings

The reliable workflow became:

1. Write a positive folder in `test/`.
2. Write a false sibling in `test/wrong/`, with a name ending `_wrong`.
3. Run `odin run` on the positive folder.
4. Run `try.sh` with the worker's own binary.
5. Require the strict round to be clean of false proofs and unexplained timeouts.
6. Run `playground/type_audit/check.sh` after semantic changes.

The false folder is not optional. A feature that proves the intended case but also proves a false mutation is worse than an unsupported feature. `make wrong` runs the wrong directory with examples, without examples, and without examples plus unnamed lemmas.

## 8. Process isolation, cache, and deterministic reruns

Hard Z3 queries can hang or crash. Running attempts in separate processes meant one lost query did not lose the whole run. The cache stores proved results together with a dependency certificate and also remembers how a proof was found. This made repeated runs much faster without becoming a reason to believe a proof: every check is proved again.

Good properties to preserve:

- a crashed attempt returns its worker slot;
- each theorem's result is independent of which job finished first;
- cache entries are invalidated by code, clause, dependency, and verifier-version changes;
- randomness is seeded, so a regression can be reproduced;
- `-stable` reveals proofs that only work with lucky random seeds.

## 9. `.odin-prover` sidecars and hash anchors

Standalone `.odin-prover` proofs against unmodified `core:` files proved that sidecars are a viable delivery format. Automatic `#hash` anchors made code movement visible and refused stale proofs. Tracking experiments showed the right behavior:

- a procedure that moves but keeps its code stays anchored;
- changed code produces a clear "has changed since this was written" message and exit 1;
- line-level anchors need the same hash discipline as procedure anchors;
- unchanged files should hit the cache on a second run.

Do not silently trust a stale hash. A stale proof is a false proof waiting to happen.

## 10. Reals and exact numbers

Treating `Real` as exact and modeling each float operation with a bounded error made nontrivial floating-point contracts practical. A representative contract:

```odin
// @Verif ensures abs(result - sum(a, len(a))) <= (len(a) - 1) * EPS * size(a, len(a))
sum_of :: proc(a: []f64) -> f64 { ... }
```

This works because one exact number in a calculation lifts the calculation to exact arithmetic. Preserve the explicit limitations: no NaN examples, no claims when floats become too large, and no pretending that a rounded float equals an exact real.

## 11. Reusable numeric aliases: `Nat` and `Zahl`

Using `int` in a specification means Odin wraparound. Using `Nat` or `Zahl` means exact mathematical arithmetic. The distinction was repeatedly essential:

- a pred declared `-> int` now wraps like Odin;
- `-> Zahl` and `-> Nat` remain exact;
- a lemma about `Zahl` must not be silently instantiated for `int`;
- overflow hints must distinguish a genuinely possible overflow from a conservative range.

This is a good example of a small language feature that prevents a large class of false claims.

## 12. Workflow and coordination that scaled to several agents

The multi-agent period worked when these rules were explicit:

- one task board, one mailbox, one owner per file area;
- `quiet.sh` for any timing-sensitive or whole-folder run;
- one binary per worker; never replace the shared `./odin-prover` during experiments;
- `try.sh` as the acceptance gate;
- append-only audit files with exact commands and timings;
- stop after three failed attempts and write a precise blocker;
- keep unsupported behavior visible instead of weakening the contract;
- preserve user work and never use destructive git operations.

The mailbox/mistake pattern was valuable: a second agent independently reproducing a bug found the real trigger for `ff_old_a` when the first diagnosis was too broad.

## 13. Data-oriented design: measure before changing layout

The data-oriented experiment found that compacting structs did not speed the verifier. The wins came from doing repeated work once:

- cache absolute paths instead of resolving them thousands of times;
- build optimized binaries for runs where loading dominates;
- group fields by use and keep related data together for readability;
- use a state enum instead of several booleans;
- keep Z3 terms in Z3, not in a hand-built index table.

This is a useful general lesson: data layout matters when a measured hot loop touches it. It is not a reason to make every struct smaller.

## 14. Runtime examples and mutation testing as trust builders

The `examples.odin` harnesses in the ports run the same procedures as the proofs and check concrete behavior. In addition:

- `-mutate` changes the implementation one mistake at a time and identifies contracts that do not notice;
- `-assumptions` removes one `requires` conjunct at a time;
- `-stable` repeats with different random seeds;
- `-run` executes concrete counterexamples.

The project found several real bugs this way, including overflow in a `random` helper and an interval-plus edge case. Use mutation and runtime examples on every nontrivial port. A fast proof of a weak contract is a liability.

## 15. Small standalone collection and self-formalisation tests

Two focused migrations showed the pattern that keeps the suite useful:

- `test/collections/bytes` states `has_prefix`, `has_suffix`, `equal_loop`, `index_byte_simple`, and `last_index_byte_simple` over byte slices. Five of five prove normally and strictly; three need no loop invariant at all. The test also covers `#reverse for` and byte-slice-to-string conversion.
- `test/self_formalisation/leave_out_int` proves odin-prover's own dynamic-slice helper with a bounded-length postcondition. It exercises `append`, `pop`, a search loop, and a returned sub-slice.

The pattern is: a standalone body with the real algorithm, a contract a reader can state aloud, a `main` that exercises edge cases, and a focused `try.sh` run. The test stays small enough that a failure points at one idea. This is a better use of `test/` than copying every playground experiment.

## 16. Examples that are real runs of real Odin

S2 put thirty wrong programs under the verifier and replayed every printed
counterexample in ordinary Odin (`playground/mistral/s2_examples`). All 33
`WRONG` verdicts were real: the same input broke the same clause in the real
program. That is the property that makes `WRONG` worth more than `NOT PROVED`.

Two sentences did most of the work for a reader, and both should be kept:

- `'a + b' on line 89 overflows there: 3 + 9223372036854775807 is -9223372036854775806`
  names the operator, the line and both values.
- `changing a slice without 'requires is_disjoint(a, b)', because they may overlap, isn't supported`
  names the clause that is missing, not just the operation that is unsupported.

The audit also showed that the choice of example matters as much as its
correctness: see `WHAT_DID_NOT_WORK.md` §17.

## 17. One stream decision instead of a check in every writer

`-json` used to be enforced by `if options.json do return` in `write_log`, and
that one line was wrong in both directions: it threw the human log away instead
of moving it, and it did nothing for the four other places that wrote to stdout
(`write_in_paragraphs`, `-h` through `flags`, `-attempts`, `-train`).

The fix that held was a single variable, `human_out`, plus `say_human` for the
`fmt.print` calls that used to go straight out. With one write left to stdout —
the report — the rule can be checked by grep instead of by reading every
function. `ODIN_PROVER=... sh playground/mistral/m1_json/check.sh` is 21 checks and
takes a few seconds.

## 18. `-only` as a filter on the report, not only on the work

`-only` already chose what to prove but not what to say, so a one-procedure
question was answered with seven lines and `7 proved`. Once the same predicate
(`is_chosen`) decides the lines and every counter in the summary, the two cannot
disagree, and JSON inherits the fix for free.

The trap worth remembering: `is_listed` was assigned twice in the same loop
iteration, and the second assignment (the watch filter) silently undid the first.
The first run after the "fix" still listed seven. A boolean that two different
concerns write is worse than two booleans.

## 19. A result printed on its own

The example line had two facts and one gate: `if one.input != ""` around
`with <input>, it returns <result>`. A procedure without parameters lost both.
The fix is the smallest useful shape — print the result by itself when there is
no input — and the checks around it matter as much as the line: a named result,
a string, a procedure with no result at all, and a break before the return that
must not claim one.
