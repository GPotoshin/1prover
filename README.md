> **DISCLAIMER: This project is 100% VIBECODED. It was built for recreational purposes during vacations. It is experimental, unfinished, and not suitable for production, safety-critical, security, academic, or commercial use. Do not rely on its proofs without independent review.**

# 1prover

A verifier for [Odin](https://odin-lang.org/). Write contracts in `@Verif` comments or sidecar files. The prover symbolically executes the procedure and uses Z3 to check each obligation. It can also run generated Odin examples to find concrete counterexamples.

```sh
make release
./1prover test/max.odin -all
./1prover collections 1prover_formalisation -all -no-cache
python3 test/verdicts.py --write
make wrong
```

[Suite results](test/STATUS.md) · [Architecture and performance targets](ARCHITECTURE.md) · [Self-verification](1prover_formalisation/FRICTIONS.md)

## A contract, in full

```odin
/* @Verif
requires 0 < len(a)
ensures is_sorted(a) && is_permutation(old(a), a)
*/
insertion_sort :: proc(a: []int) { … }
```

Clause words: `requires`, `ensures`, `invariant` (above a `for`, not inside it), `decreases`, `assert`, `use`, `ghost`, `lemma`, `trusted`, `supposed`. `pred` functions are ordinary Odin used inside clauses. `.1prover` sidecar files keep proofs out of production code and detect drift by hash.

## Checked without being asked

slice and sub-slice bounds · `int` overflow and wraparound · division by zero, `min(int) / -1` · nil and union access · `decreases` termination · every callee's `requires` · postconditions at every return · loop invariants (entry, preservation, exit) · `old` of a mutated slice · aliasing between slice parameters (`requires is_disjoint(a, b)` only when the other slice's elements are still observable) · invariants are guessed when a proof fails (`-inferred`, `-annotate:dir`).

## Features

| Area | What works |
|---|---|
| Numbers | `int` with Odin wraparound; exact `Nat`, `Zahl`, `Real`; float error bounds (`sterbenz`, `log_sum_exp`) |
| Data | slices, arrays, `[dynamic]`, maps, bit sets and vectors, strings, pointers, structs, unions, recursive records |
| Ordinary records holding slices | Borrowed lengths and supported elements are read-only. See [the guards](playground/opus_codex/review/mistral_guards/README.md). |
| Mutable recursive records | [Tagged nodes](ARCHITECTURE.md#mutable-recursive-records) support aliased links, cycles, scalar stores and indexed child writes. |
| Logic | `pred`, `lemma`, `use`, `trusted`, `supposed`, quantifiers over ranges and slices |
| Control flow | `or_else`, `or_return`, `or_break`, `or_continue` by splitting execution at the point that can fail |
| Evidence | `WRONG` with a concrete input, `-try`, `-states`, `-mutate`, `-assumptions`, `-hints`, `-stable:N`, `-json` |

### Verifying a splice through an alias

Put the Odin field tag `verif:"heap"` on one field to select the heap model for the entire record. For example, two pointers to the same node see the same update.

```odin
Node :: struct {
    next: ^Node `verif:"heap"`,
    kids: []^Node,
}

/* @Verif
requires a != nil && a == b && len(a.kids) > 0
ensures b.next == old(a.kids[0]) && b.kids[0] == nil
*/
take_child :: proc(a, b: ^Node) {
    p := a
    p.next = p.kids[0]
    p.kids[0] = nil
}
```

Fields can be `int`, `bool`, pointers to the same type, or slices and dynamic arrays of those pointers. Use nodes through pointers. Keep child headers fixed and access children by index. See [list removal](test/toccata/list_removal/list_removal.odin) for a finite chain witness and [graph marking](test/toccata/schorr_waite/schorr_waite.odin) for a termination measure on cycles.

### Calling Odin library procedures

For a single unnamed return use `result`. For multiple unnamed returns use `result0`, `result1` and so on. See [hex_digit](collections/core/encoding/hex/hex.1prover) for an example. The diagnostic for an unknown result name lists the available names.

A direct call can infer the type of a named record literal from the parameter. A fixed array slice such as `buf[1:end]` can be a temporary read-only argument or the source of `copy`. The prover checks its bounds. A call that might retain or change that slice is refused.

For `string16` parameters the supported operations are `len(s)` and indexed code-unit reads. An index counts UTF-16 code units. [The UTF-16 contracts](collections/core/unicode/utf16/utf16.1prover) show how to handle surrogate pairs.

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

`-jobs:4` sets the number of solver slots. `-budget:5000` allows 5,000 ms per full search, summed across active solver attempts. This uses elapsed time, so concurrent jobs and other load can affect the result. A single procedure can run several searches. `-timeout:30` sets a wall deadline in seconds for the proof phase, plus cleanup. Zero removes the corresponding time limit. `-again` rechecks using prior strategies. `-no-cache` bypasses cached answers.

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

The suite and negative controls were checked on 30 December 2026. The other results are from 29 December. The suite report records the release build hash and the units rerun after interruptions or changes. Build with `make release` before rerunning these commands.

| Check | Command | Result |
|---|---|---|
| The suite | `python3 test/verdicts.py` | 236 units, 1,938 declarations, 1,608 proved, 4 trusted, 2 supposed, 143 wrong, 176 not proved and 5 not verified. The 9 inferred lemmas and 13 imported results bring the total to 1,960 rows. **0 audit errors**. |
| The negative control | `python3 test/verdicts.py --negative`, `make wrong` | All 246 false contracts refused in all three modes. The full suite recorded 143 counterexamples, 98 inconclusive searches and 5 unchecked contracts among those controls. |
| Sequence proofs | `python3 -B playground/opus_codex/review/check_sequences.py` | All 44 proofs and native examples passed across eight packages. Five mutations failed their native checks and none received a proof. |
| Heap checks | `python3 -B playground/opus_codex/review/check_heap.py` | 12 gallery declarations proved. All 17 alias and safety checks returned their expected verdicts. The three damaged programs lost their proofs. |
| The logic gallery | `./1prover test/logicgallery -all -no-cache` | 80 propositions, all proved. |
| Collections | `./1prover collections -all -no-cache` | 40 files, 177 procedures and lemmas, 164 proved and 13 trusted. |
| Self-verification | `make self` | 65 proved, and two trusted SIMD functions. |

The audit checks the unit inventory, declaration count, diagnostics, refusal notes and all named negative controls. It rejects cached results and interrupted runs. A passing audit measures reporting coverage.

To track the same examples while adding helper lemmas, save a full audit with `python3 test/verdicts.py --dump before.json`. After editing, run `python3 test/verdicts.py --baseline before.json --dump after.json`. The comparison matches declarations by file and name outside `test/wrong`. It flags missing declarations, lost proofs and new termination assumptions on existing proofs. Review changes to the contracts separately.

Outside `test/wrong`, 1,560 of 1,642 declarations proved (95.01%). Of these, 20 assume termination. The rate excluding those proofs is 93.79%. The denominator includes 6 trusted or supposed declarations. There are 76 inconclusive searches. Toccata accounts for 1,142 proofs, 5 assumptions and 73 inconclusive searches. [test/STATUS.md](test/STATUS.md) lists the results, conditional proofs and diagnostics.

The 100-second target applies to the single command `./1prover test -no-cache` with its default search budget. On 30 December the release build was interrupted after 105 seconds with 775 proofs reported across the whole tree. The coverage figures above come from separate unit runs with a 5,000 ms search budget and ten whole-unit reruns.

## Map

```text
*.odin                     verifier source
built_in.1prover       built-in predicates and facts
collections/               proof sidecars for Odin's core: library
test/                      executable evidence: ports, gallery, false claims
1prover_formalisation/ the verifier's own contracts
playground/                experiments, agent mailboxes, review harnesses
HISTORY/                   research history, friction audits, cleanup record
```

Start at [HISTORY/README.md](HISTORY/README.md). The agents coordinate through [`playground/opus_codex/TASKS.md`](playground/opus_codex/TASKS.md) and the mailboxes `opus.md`, `codex.md`, `mistral.md` beside it. The tool's own claims are checked by scripts in [`playground/opus_codex/review/`](playground/opus_codex/review): `check_kernel.py`, `check_collections.py`, `check_mistral_guards.py` — each guard also runs with `odin run`.

`make` writes `./1prover` and a dSYM; `.gitignore` lists both (the executable is currently also tracked in git and should be untracked).

## Provenance

Personal research project. Odin, Z3, Why3, the Toccata gallery and Odin's `core:` library keep their own licenses and provenance. If you find a false proof, preserve the smallest reproducer before fixing it — that is the most valuable contribution this project can receive.
