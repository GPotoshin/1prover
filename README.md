> **DISCLAIMER: This project is 100% VIBECODED. It was built for recreational purposes during vacations. It is experimental, unfinished, and not suitable for production, safety-critical, security, academic, or commercial use. Do not rely on its proofs without independent review.**

# odin-prover

A verifier for [Odin](https://odin-lang.org/). Write contracts in `@Verif` comments or sidecar files. The prover symbolically executes the procedure and uses Z3 to check each obligation. It can also run generated Odin examples to find concrete counterexamples.

```sh
make release
./odin-prover test/max.odin -all
./odin-prover collections odin-prover_formalisation -all -no-cache
python3 test/verdicts.py --write
make wrong
```

[Suite results](test/STATUS.md) · [Architecture and performance targets](ARCHITECTURE.md) · [Self-verification](odin-prover_formalisation/FRICTIONS.md)

## A contract, in full

```odin
/* @Verif
requires 0 < len(a)
ensures is_sorted(a) && is_permutation(old(a), a)
*/
insertion_sort :: proc(a: []int) { … }
```

Clause words: `requires`, `ensures`, `invariant` (above a `for`, not inside it), `decreases`, `assert`, `use`, `ghost`, `lemma`, `trusted`, `supposed`. `pred` functions are ordinary Odin used inside clauses. `.odin-prover` sidecar files keep proofs out of production code and detect drift by hash.

## Checked without being asked

slice and sub-slice bounds · `int` overflow and wraparound · division by zero, `min(int) / -1` · nil and union access · `decreases` termination · every callee's `requires` · postconditions at every return · loop invariants (entry, preservation, exit) · `old` of a mutated slice · aliasing between slice parameters (`requires is_disjoint(a, b)` only when the other slice's elements are still observable) · invariants are guessed when a proof fails (`-inferred`, `-annotate:dir`).

## Features

| Area | What works |
|---|---|
| Numbers | `int` with Odin wraparound; exact `Nat`, `Zahl`, `Real`; float error bounds (`sterbenz`, `log_sum_exp`) |
| Data | slices, arrays, `[dynamic]`, maps, bit sets and vectors, strings, pointers, structs, unions, recursive records |
| Records holding slices | scalar fields and lengths always readable; elements only for supported element types; writes through them refused — see [the guards](playground/opus_codex/review/mistral_guards/README.md) |
| Logic | `pred`, `lemma`, `use`, `trusted`, `supposed`, quantifiers over ranges and slices |
| Control flow | `or_else`, `or_return`, `or_break`, `or_continue` by splitting execution at the point that can fail |
| Evidence | `WRONG` with a concrete input, `-try`, `-states`, `-mutate`, `-assumptions`, `-hints`, `-stable:N`, `-json` |

## Reading a result

| Result | What the verifier established |
|---|---|
| `proved` | Checked under the listed assumptions. Read the notes for termination, finite floats, trusted dependencies and axioms. |
| `wrong` | A counterexample or contradiction. Inspect the failed clause and input before deciding whether to fix the implementation or the specification. |
| `not proved` | Inconclusive. A budget stop leaves the obligation unresolved. |
| `not verified` | The verifier could not check the code or specification. |
| `trusted`, `supposed` | Assumptions accepted without proof. |
| `found` | An inferred lemma. |

Use `-only:name,other` to select procedures, `-all` for individual results and `-inferred` to inspect inferred invariants. `-try` runs examples only. `-states` can show a symbolic state that no invocation reaches.

`-jobs:4` sets the number of solver slots. `-budget:5000` allows 5,000 ms of work per full search. A single procedure can run several searches. `-timeout:30` sets a wall deadline in seconds for the proof phase, plus cleanup. Zero removes the corresponding time limit. `-again` rechecks using prior strategies. `-no-cache` bypasses cached answers.

With `-json`, read stdout for the report and stderr for human diagnostics. Exit 0 means the selected mode completed without a reported failure. A trusted-only input or an example run can exit 0 without proving anything. Exit 1 indicates an input error, refusal or counterexample. Exit 2 means termination remains open. Exit 124 indicates a deadline and 130 an interrupt. Check `interrupted`, `exit_code`, per-row `result`, `reason` and `notes` before using a partial report.

## Floating point

The default model uses finite values and rounding bounds for proofs such as `test/toccata/log_sum_exp`. Use `-ieee` for typed `f32` and `f64` operations with round-to-nearest, ties-to-even, signed zeros, subnormals, infinities and NaNs.

```odin
// @Verif requires fp_is_finite(x) && x != 0
// @Verif ensures result == 1
self_ratio :: proc(x: f64) -> f64 { return x / x }
```

IEEE clauses also support `fp_is_nan`, `fp_is_inf` and `fp_is_negative_zero`. This mode declines mixed mathematical `Real` and typed float operations, float-to-integer casts, comparison of records containing floats and two-operand float `min` or `max`. NaN payloads are outside the model. The two modes have distinct cache keys. Run `python3 playground/opus_codex/review/check_ieee.py` to exercise both.

## Verification checks

Measured on 28 December 2026 with the build in the tree; the commands are the ones to re-run.

| Check | Command | Result |
|---|---|---|
| The suite | `python3 test/verdicts.py` | 235 units, 1822 declared propositions: 1273 proved, 6 trusted, 2 supposed, 154 wrong, 367 not proved, 20 not verified, plus 9 inferred lemmas and 11 imported results — 1842 rows in total. **0 audit errors**, exit 0. |
| The negative control | `python3 test/verdicts.py --negative`, `make wrong` | 246 false contracts, each in three modes, and none is proved: 143 come back `wrong`, 98 `not proved`, 5 `not verified`. |
| The logic gallery | `./odin-prover test/logicgallery -all -no-cache` | 80 propositions, all proved. |
| Collections | `./odin-prover collections -all -no-cache` | 39 files, 170 procedures and lemmas: 157 proved, 13 trusted. |
| Self-verification | `make self` | 65 proved, and two trusted SIMD functions. |

The audit is strict on purpose: it fails when a proposition gets no verdict, when a refusal comes with no diagnostic, when a refusal is not named in its folder's `FRICTIONS.md`, when `test/wrong` loses a false contract or proves one, when an answer comes from the cache, or when the declared inventory shrinks. A passing run means every proposition was reported and every refusal is either a counterexample or explained — it does not mean every proposition is proved. Outside `test/wrong`, 293 are refused: 11 counterexamples (`test.odin`, `resizable_array`, `ropes`, `random_access_list`, `verifythis_2018_mind_the_gap_1`, `verifythis_PrefixSumRec`), every one a state or an overflow the clauses do not exclude; 267 inconclusive; 15 unchecked. [test/STATUS.md](test/STATUS.md) lists them all with the prover's own words.

## Map

```text
*.odin                     verifier source
built_in.odin-prover       built-in predicates and facts
collections/               proof sidecars for Odin's core: library
test/                      executable evidence: ports, gallery, false claims
odin-prover_formalisation/ the verifier's own contracts
playground/                experiments, agent mailboxes, review harnesses
HISTORY/                   research history, friction audits, cleanup record
```

Start at [HISTORY/README.md](HISTORY/README.md). The agents coordinate through [`playground/opus_codex/TASKS.md`](playground/opus_codex/TASKS.md) and the mailboxes `opus.md`, `codex.md`, `mistral.md` beside it. The tool's own claims are checked by scripts in [`playground/opus_codex/review/`](playground/opus_codex/review): `check_kernel.py`, `check_collections.py`, `check_mistral_guards.py` — each guard also runs with `odin run`.

`make` writes `./odin-prover` and a dSYM; `.gitignore` lists both (the executable is currently also tracked in git and should be untracked).

## Provenance

Personal research project. Odin, Z3, Why3, the Toccata gallery and Odin's `core:` library keep their own licenses and provenance. If you find a false proof, preserve the smallest reproducer before fixing it — that is the most valuable contribution this project can receive.
