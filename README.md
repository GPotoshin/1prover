> **DISCLAIMER: This project is 100% VIBECODED. It was built for recreational purposes during vacations. It is experimental, unfinished, and not suitable for production, safety-critical, security, academic, or commercial use. Do not rely on its proofs without independent review.**

# 1prover

A verifier for [Odin](https://odin-lang.org/). Write contracts in `@Verif` comments or in `.1prover` sidecar files. The prover symbolically executes the procedure and asks Z3 about every obligation, so the answer is about the code as it is written, not about a translation of it. When a proof fails it can run generated Odin programs to find a concrete input that breaks the clause.

It also verifies Odin's own `core:` and `base:` library that way, and it verifies itself: the contracts of `strings.odin`, `slice.odin`, `main.odin` and the rest of this repository are checked by the same binary you are reading about.

```sh
make release
./1prover test/max.odin -all
./1prover collections 1prover_formalisation -all -no-cache
python3 test/verdicts.py --write
make wrong
make self
```

[Suite results](test/STATUS.md) · [Architecture and performance targets](ARCHITECTURE.md) · [Self-verification](1prover_formalisation/FRICTIONS.md) · [What Odin's library proves](collections/README.md)

## Building

`make` needs an Odin toolchain and Z3 5.1.0, other versions are untested, as a `libz3.a` reachable at `z3/libz3.a`. The Makefile searches the usual install locations and links what it finds there, `make Z3_CANDIDATES=/path/to/libz3.a` overrides the search, and with nothing found it stops with download instructions before building anything. `make release` builds the same binary at `-o:speed`: it loads the files three times as fast, and the proofs take as long as they take, because that is Z3.

## A contract, in full

```odin
/* @Verif
requires 0 < len(a)
ensures is_sorted(a) && is_permutation(old(a), a)
*/
insertion_sort :: proc(a: []int) { … }
```

`pred` functions are ordinary Odin used inside clauses. A `.1prover` sidecar file keeps the contract out of the production code and out of the binary: it repeats the package and the imports, then attaches blocks to procedures by path, name and a hash of what they contain.

## The clause language

| Word | Where it stands | What it says |
|---|---|---|
| `requires` | in a contract | What the procedure may assume, and what every call of it has to establish. |
| `ensures` | in a contract | What the procedure gives back, at every return. `old(x)` is the value on entry. |
| `invariant` | above a `for`, not inside it | True on entry, after every round, and after the loop. |
| `decreases` | in a contract or a loop | A measure that goes down in every call or round: what termination rests on. |
| `assert` | inside the procedure | A point where something must be true: checked on every path that reaches it. |
| `use` | inside the procedure | Names lemmas to use at that point instead of letting the search pick. |
| `label` | inside the procedure | Names a point in the code, so `at(x, L)` is what `x` was there. |
| `ghost` | inside the procedure | A variable that exists only in the proof. |
| `where` | on a contract's parameter | A condition on the type parameters, as Odin's own `where` clause. |
| `trusted` | in a contract | Accepted without a proof, and reported as such. |

Declarations a clause file may contain: `pred`, `lemma`, `axiom`, and the `type` and `struct` definitions they need. `axiom` is reported as `supposed`, never as `proved`.

Notation: `&&`, `||`, `!`, `==>`, `<==>`, `=>`, `<>`, `/\`, `\/` (the last five are for people who come from other provers), `forall` and `exists` over ranges and over slice contents, `x in a..<b`, `old(e)`, `at(x, L)` for the value at a label, `result` for a single unnamed return and `result0`, `result1` … for the rest.

Besides comments, a contract can be an attribute, `@(Verify=../main.odin:is_source#22b319e731e2359e)`. The hash is of the tokens of the procedure or of the line. If the code moved or changed, the prover looks for where it is now by the hash and by the lines around it, and writes the new place and hash into the file. A wrong guess does no harm: everything is proved again for the code as it stands.

## Checked without being asked

- slice and sub-slice bounds, including `a[i:j]` and `a[i:]`
- `int` overflow and Odin's wraparound
- division by zero, and `min(int) / -1`
- nil dereference, and access to the wrong arm of a union
- `decreases` termination, for recursion and for loops
- every callee's `requires` at the call, including inlined ones
- postconditions at every return, including the ones inside a loop
- loop invariants: on entry, after each round, and after the loop
- `old(e)` of a slice that the procedure then mutates
- aliasing between slice parameters: `requires is_disjoint(a, b)` exactly when the other slice's elements are still observable
- the failure paths of `or_else`, `or_return`, `or_break` and `or_continue`, by splitting execution where it can fail
- every arm of a `switch`, and `defer`
- what Odin's own library actually does, learned by compiling and running it (`-log-runs` shows the runs and keeps them)

Invariants are guessed when a proof fails (`-inferred`, `-annotate:dir`), and the guesses are reported so they can be written down as real clauses.

## What is modelled

| Area | What is understood |
|---|---|
| Integers | `int` with Odin's wraparound; exact `Nat`, `Zahl` and `Real` on top of it |
| Floating point | finite values with rounding and error bounds (`sterbenz`, `log_sum_exp`); `-ieee` for typed `f32`/`f64` instead |
| Data | slices, fixed arrays, `[dynamic]`, maps, bit sets and bit vectors, `string` and `string16`, pointers, structs, unions, enums |
| Records holding slices | Borrowed lengths, and the supported elements, are read-only. See [the guards](playground/opus_codex/review/mistral_guards/README.md). |
| Mutable recursive records | [Tagged nodes](ARCHITECTURE.md#mutable-recursive-records) support aliased links, cycles, scalar stores and indexed child writes. |
| Procedure values | `proc` parameters, and what a call through one may be |
| Control flow | `if`, `for` with all its forms, `switch`, type switch, `defer`, `or_*`, early `return`, `break` and `continue` |
| Ghosts | Variables and state that exist only in proofs |

## Proof search

Symbolic execution walks the procedure once per path, with Z3 deciding which paths disagree with the clauses. What it tries, in order, is configurable and countable:

- **Strategies**: `unfold`, `products`, `unfold-hypothesis`, `smallest-example`, `unfold-with-lemmas`, `recursive`, `recursive-with-facts`, `small-examples`, `everything`, `examples-with-facts`.
- **Schemas**: 33 shapes for a guess, each with a name — `clause`, `clause-up-to`, `clause-in-range`, `clause-in-recursion`, `clause-after-first`, `quantifier-so-far`, `returned-so-far`, `one-more-round`, `requires-for-rest`, `outer-invariant`, `rest-unchanged`, `one-way`, `in-step`, `not-faster`, `multiple`, `ordered`, `condition`, `same-factor`, `ghost-sum`, `passed`, `cut-off`, `both-ends`, `kept-element`, `counted`, `written`, `same-answer`, `right-for-rest`, `same-difference`, `call-so-far`, `in-progress`, `taken-apart`, `rest-of-list`, `idea`.
- **Ideas**: invariants put together from the code itself when nothing written down proves, `-no-ideas` turns that off.
- **Induction and automatic lemmas**: lemmas that the search invents and then proves, reported as `found`.
- **Quantifiers**: `forall` and `exists` over ranges and over slice contents, instantiated where they are needed.
- **Counterexamples**: a violated obligation is searched for a concrete input, printed as `WRONG` with the state that gets there. `-states` also shows a state the clauses allow that no invocation reaches.
- **Native examples**: `-try` generates inputs, compiles them into an Odin program and runs it, so a failure is a real failing run rather than a model.

`-without:?` prints the schemas and strategies, `-without:condition,ordered` leaves some out, `-schemas` counts what each of them achieved and re-proves what used it, `-attempts` prints them for every check, and `-record`/`-train` learn the order from experience.

## Reading a result

| Result | What the verifier established |
|---|---|
| `proved` | Checked under the listed assumptions. Read the notes for termination, finite floats, trusted dependencies and axioms. |
| `wrong` | A counterexample or contradiction. Inspect the failed clause and input before deciding whether to fix the implementation or the specification. |
| `not proved` | Inconclusive. A budget stop leaves the obligation unresolved. |
| `not verified` | The verifier could not check the code or specification. |
| `trusted`, `supposed` | Assumptions accepted without proof. |
| `found` | An inferred lemma. |
| `never ran`, `partly tried` | The search never reached it, or gave up partway. |
| `not broken` | The negative control still refuses, as it must. |

Exit codes: `0` the selected mode completed, `1` an input error, a refusal or a counterexample, `2` termination is still open, `124` a `-timeout` deadline, `130` an interrupt. A trusted-only input, and `-try`, can exit 0 without proving anything.

With `-json`, stdout is one document and stderr stays human. It has `proved`, `exit_code`, `interrupted`, `summary`, `error`, `lines`, `milliseconds`, `work_milliseconds`, `theorems` (`name`, `file`, `line`, `result`, `reason`, `from_cache`, `milliseconds`, `notes`) and `messages` (`file`, `line`, `kind`, `theorem`, `text`, `details`). Check `interrupted` and `exit_code` before using a partial report.

## Every flag

| Flag | What it does |
|---|---|
| `-file-name:<path>` | An `.odin` or `.1prover` file, or a directory to verify all of them in it and below. What they import is verified as far as they need it. |
| `<path> …` | More files or directories to verify in the same run. |
| `-only:a,b` | Verify only these procedures and lemmas. What they rely on is verified too. |
| `-all` | List individual results, including the conditions on a proof. |
| `-inferred` | Print the invariants that were found for loops and not written down. |
| `-try` | Test generated inputs without a proof. A counterexample exits 1; exit 0 proves nothing. |
| `-jobs:<n>` | Concurrent solver slots. 0 selects half the cores, at least one. |
| `-budget:<ms>` | Solver work in ms per full search; a proposition can need several. Default 60000, 0 disables. |
| `-timeout:<s>` | Wall-clock seconds for the proof phase plus cleanup. Partial results, exit 124. |
| `-seed:<n>` | The proof search seed. `-stable` repeats with different ones. |
| `-stable:<n>` | Prove everything n more times with other random numbers and report proofs that don't always work or take much longer. |
| `-ieee` | IEEE 754 `f32`/`f64`: NaNs, infinities, signed zeros. The default mode is for `Real` error bounds. |
| `-no-cache` | Ignore cached results and strategies for this run. |
| `-again` | Recheck cached results, trying the previous strategies first. |
| `-keep` | Write `1prover.cbor` next to the code: what proves each theorem, and what is always true in its loops. |
| `-annotate:<dir>` | Write a copy of the code with every invariant that was found in it. |
| `-checks` | Print everything that had to be checked, and how long each took. |
| `-attempts` | Print which strategies were tried for the checks, and how long that took. |
| `-times` | Print how long each part of the work takes. |
| `-states` | For what isn't proved, also print a state that the clauses allow. The code may never get there. |
| `-mutate` | Make small mistakes in the code one at a time, and name the ones nobody would notice because everything is still proved. |
| `-assumptions` | Leave out every part of a `requires` one at a time, and name the ones the proofs don't need. |
| `-hints` | Find the invariants, asserts, uses and labels that the proofs don't need. |
| `-schemas` | Count what each schema and strategy achieved, and re-prove without a schema what used it. |
| `-without:a,b` | Do without schemas and strategies. `-without:?` lists them, `-without:examples` stops giving up on an input that breaks, `-without:lemmas` uses only the lemmas a `use` names. |
| `-record:<dir>` | Try every strategy for everything that isn't easy and write down what each achieved. For `-train`. |
| `-train:<dir>` | Learn from what `-record` wrote which strategies and guesses are worth a try. |
| `-blind:part` | With `-train`: hide part of the formulas (`tree`, `names`, `types`, `numbers`) to see what it is worth. |
| `-untrained` | Use the strategies and guesses in the written-down order, and nothing learned. |
| `-no-ideas` | Don't look for invariants nobody wrote when a proof fails. |
| `-ask:"12: x > 0"` | Is something always true at the start of line 12? For one file. |
| `-watch` | Do it again whenever a file changes. What is in the cache isn't listed. |
| `-json` | JSON on stdout, diagnostics on stderr. |
| `-log-clauses` | Print the text of the `@Verif` comments and of the blocks in `.1prover` files. |
| `-log-trees` | Print the syntax tree of every clause and `pred`. |
| `-log-z3` | Print everything Z3 is asked, in its own language. |
| `-log-runs` | Print what Odin says about the library the procedures run in, and keep it. |

## Caching and what is learned

Answers are cached per obligation, keyed by the code and the clauses, so a second run on unchanged code is instant and `-no-cache` is how to see the real cost. `-again` keeps the strategies that worked before and tries them first.

`-keep` writes more than the cache does: `1prover.cbor` holds, for every theorem, the strategies, seeds and invariants that prove it, and every fact that is always true in its loops. It is read whenever it is there, it makes proofs faster on another machine and after an edit, and it can only ever make a proof faster — every check is still proved again, so an outdated or foreign file cannot turn into a false proof. `-annotate:dir` writes the same knowledge as code: a copy of the files where a needed invariant is a clause and the rest are comments.

The proof search also learns. `-record` runs every strategy on what is not easy and records what worked; `-train` turns that into the order the search tries things in; `-blind` leaves part of the formulas out to measure what that part was worth; `-untrained` ignores all of it. The weights that ship are in `learning/`.

## Verifying a splice through an alias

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

## Calling Odin library procedures

For a single unnamed return use `result`. For multiple unnamed returns use `result0`, `result1` and so on. See [hex_digit](collections/core/encoding/hex/hex.1prover) for an example. The diagnostic for an unknown result name lists the available names.

A direct call can infer the type of a named record literal from the parameter. A fixed array slice such as `buf[1:end]` can be a temporary read-only argument or the source of `copy`. The prover checks its bounds. A call that might retain or change that slice is refused.

For `string16` parameters the supported operations are `len(s)` and indexed code-unit reads. An index counts UTF-16 code units. [The UTF-16 contracts](collections/core/unicode/utf16/utf16.1prover) show how to handle surrogate pairs.

Some of what Odin's library does is built into the clause language, because Z3 has to know more about it than its definition says. Clause functions: `is_permutation(a, b)` and `is_permutation(a, b, from, to)`, `is_swapped` (also spelled `exchange`), `count_equal` (also `count`), `with_element(a, i, e)`, and `is_disjoint(a, b)` (also `disjoint`), which is the one a `requires` uses when two slices must not be observed through each other. The predicates that merely have a definition are in [built_in.1prover](built_in.1prover): `is_sorted`, `is_sorted_down`, `is_strict_weak_order`, and the `List_Of` helpers `list_length`, `list_element`, `list_rest`, `list_front`, `list_joined`. A `pred` of your own with the same name and parameter types takes their place.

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

The audit checks the unit inventory, declaration count, diagnostics, refusal notes and all named negative controls. It rejects cached results and interrupted runs. A passing audit measures reporting coverage. The script behind `make self`, `1prover_formalisation/check.sh`, pins the exact targets every file has to prove, so it also reports it when a proof starts to pull a new lemma in: extending the list in that script is then the fix.

To track the same examples while adding helper lemmas, save a full audit with `python3 test/verdicts.py --dump before.json`. After editing, run `python3 test/verdicts.py --baseline before.json --dump after.json`. The comparison matches declarations by file and name outside `test/wrong`. It flags missing declarations, lost proofs and new termination assumptions on existing proofs. Review changes to the contracts separately.

Outside `test/wrong`, 1,560 of 1,642 declarations proved (95.01%). Of these, 20 assume termination. The rate excluding those proofs is 93.79%. The denominator includes 6 trusted or supposed declarations. There are 76 inconclusive searches. Toccata accounts for 1,142 proofs, 5 assumptions and 73 inconclusive searches. [test/STATUS.md](test/STATUS.md) lists the results, conditional proofs and diagnostics.

The 100-second target applies to the single command `./1prover test -no-cache` with its default search budget. On 30 December the release build was interrupted after 105 seconds with 775 proofs reported across the whole tree. The coverage figures above come from separate unit runs with a 5,000 ms search budget and ten whole-unit reruns.

## Map

```text
*.odin                     verifier source
built_in.1prover           built-in predicates and facts
collections/               proof sidecars for Odin's core: and base: library
test/                      executable evidence: ports, gallery, false claims
1prover_formalisation/     the verifier's own contracts
playground/                experiments, agent mailboxes, review harnesses
HISTORY/                   research history, friction audits, cleanup record
```

Start at [HISTORY/README.md](HISTORY/README.md). The agents coordinate through [`playground/opus_codex/TASKS.md`](playground/opus_codex/TASKS.md) and the mailboxes `opus.md`, `codex.md`, `mistral.md` beside it. The tool's own claims are checked by scripts in [`playground/opus_codex/review/`](playground/opus_codex/review): `check_kernel.py`, `check_collections.py`, `check_mistral_guards.py` — each guard also runs with `odin run`.

`make` and `make release` write `./1prover`, which `.gitignore` lists. `make wrong` runs the negative controls, `make verdicts` rewrites `test/STATUS.md`, and `make self` proves the verifier with itself.

## Provenance

Personal research project. Odin, Z3, Why3, the Toccata gallery and Odin's `core:` library keep their own licenses and provenance. If you find a false proof, preserve the smallest reproducer before fixing it — that is the most valuable contribution this project can receive.
