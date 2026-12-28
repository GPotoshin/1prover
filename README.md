> **DISCLAIMER: This project is 100% VIBECODED. It was built for recreational purposes during vacations. It is experimental, unfinished, and not suitable for production, safety-critical, security, academic, or commercial use. Do not rely on its proofs without independent review.**

# odin-prover

A verifier for [Odin](https://odin-lang.org/). Contracts live in `@Verif` comments next to ordinary Odin code; odin-prover executes each procedure symbolically and asks Z3 about every obligation. A failed proof gets a concrete counterexample, which can be run in real Odin. Goal: **as few handwritten clauses as possible**, in about **1 s per 1000 lines**.

```sh
make && ./odin-prover -help
./odin-prover collections odin-prover_formalisation -all -no-cache   # collections + its own kernel
make wrong                                                            # no _wrong claim may be proved
```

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
| Evidence | `WRONG` with a concrete input, `-try`, `-run`, `-states`, `-mutate`, `-assumptions`, `-hints`, `-stable:N`, `-json` |

## State — 28 December 2026, 09:44

Measured with `./odin-prover -all -no-cache -jobs:8` on this machine, build `make release` from commit `2916b3e`.
Several agents edit this tree at once, so treat the counts as a timestamp, not a constant — re-run the command.

| Input | Result | Time | s per 1000 |
|---|---|---:|---:|
| `collections` | 140 proved, 13 trusted | 1.08 s | 1.1 |
| `odin-prover_formalisation` (its own kernel) | 62 proved, 2 trusted, 1 not verified | 1.85 s | 0.1 |
| both in one run | 198 proved, 13 trusted, 1 not verified | 2.39 s | 0.2 |
| `test/logicgallery` | 80 / 80 proved | 0.50 s | 0.5 |
| `review/mistral_guards` | 23 proved, 3 wrong, 1 not proved, 7 not verified | — | — |

The one `not verified` is a new self-check target, `without_dollars`: it calls `strings.replace_all`, which has no
contract yet. That is the tool refusing to guess, which is the intended behaviour.

- `make wrong` is green: 296 procedures in each of three modes, and no `_wrong` claim proved (normal mode: 145 counterexamples, 98 not proved, 5 unsupported; the strict modes leave 243 and 242 unproved). Note that `make wrong` rebuilds `./odin-prover` first — use `make release` afterwards if you want the fast binary.
- `test/` is **not green** and has no single number: 211 Toccata folders, 168 of them carrying a `FRICTIONS.md`. The unit of measurement is one package or one folder. Refusals are reported as `not verified` with their reason; a `WRONG` keeps its counterexample.
- Closed since the last README: the map-insert panic, ten bit-vector shift errors, and the three 27 December slice defects — a `trusted` procedure was refused by the `is_disjoint` gate, the gate demanded separation for a slice nobody reads, and the message named the innocent slice first. `test/toccata/koda_ruskey` is green now (2 proved, 2 trusted) with no change to the port.
- Open: five `odin build` warnings about possible stack references (analysed as false positives, not yet silenced); no concurrency model; no NaN or infinity reasoning; `trusted` clauses are unchecked; a hard query is bounded by `-budget`, not guaranteed to finish (`-budget:3000` turns the old `mergesort_list` hang into a 3.4 s run).
- Speeds move with the machine and with what counts as a line. The reference measurements and their caveats are in [HISTORY/KERNEL-2026-12-27.md](HISTORY/KERNEL-2026-12-27.md); the full investigation of why `test/` is not green is in [HISTORY/NOT-GREEN-2026-12-27.md](HISTORY/NOT-GREEN-2026-12-27.md).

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
