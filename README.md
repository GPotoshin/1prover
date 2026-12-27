> **DISCLAIMER: This project is 100% VIBECODED. It was built for recreational purposes during vacations. It is experimental, unfinished, and not suitable for production, safety-critical, security, academic, or commercial use. Do not rely on its proofs without independent review.**

# odin-prover

odin-prover is an experimental verifier for [Odin](https://odin-lang.org/). It reads ordinary `@Verif` comments next to ordinary Odin code, executes each procedure symbolically, and asks Z3 whether every contract, loop invariant, index bound, overflow, division, nil access, and termination obligation holds. When a proof fails it tries to show a concrete counterexample, and it can run that example in real Odin.

The goal is to verify Odin with **as few handwritten clauses as possible** in about **1 second per 1000 lines**. The [focused kernel measurements](HISTORY/KERNEL-2026-12-27.md) show which packages meet that budget. The older full-suite run is recorded below. A single invocation can combine files and directories, for example `./odin-prover collections odin-prover_formalisation -all -no-cache`.

This repository is also a research log. The history of what worked, what failed, and why is in [HISTORY/](HISTORY/README.md). Two pages there are worth knowing before you trust a `FRICTIONS.md`: [FRICTIONS-THAT-ARE-GONE.md](HISTORY/FRICTIONS-THAT-ARE-GONE.md) lists every recorded friction that has been re-checked and no longer exists, and [CLEANUP-2026-12-27.md](HISTORY/CLEANUP-2026-12-27.md) records what was removed from the repository and where its conclusions went.

No build output is tracked: `make` writes `./odin-prover` and its dSYM at the root, and `.gitignore` keeps both out of git. The proof files (`built_in.odin-prover`, `collections/**/*.odin-prover`, `odin-prover_formalisation/*.odin-prover`) are source and stay tracked.

## Build and run

Requires a recent Odin compiler and the bundled Z3 library.

```sh
make                 # debug build, faster to compile
make release         # optimised build
./odin-prover -help
```

`make` builds `./odin-prover` and signs it on macOS; both the binary and its dSYM are in `.gitignore`. A manual build:

```sh
odin build . -extra-linker-flags:"-lc++"
```

Verify one file, a folder, or the whole suite:

```sh
./odin-prover test/selection_sort.odin
./odin-prover test/toccata/counting_sort -all
./odin-prover test -all -jobs:2 -times
```

Results are `proved`, `not proved`, `wrong`, `trusted`, `supposed`, `not verified`, or `found`. The process exits nonzero when anything is unproved, which is intentional: a green exit is a claim, not a default.

Use `-no-cache` for acceptance runs. Normal runs reuse `~/.cache/odin-prover` and are much faster. `-watch` re-verifies changed files.

`-json` is for editors and other programs: stdout is exactly one JSON document and every line a person would read goes to stderr instead. The document has `proved`, `summary`, `lines`, timings, `theorems` and `messages`; when nothing could be verified (`missing file`, say) it also has `error` and `proved` is false, so a reader always gets an answer.

## A first contract

```odin
/* @Verif
ensures forall k1 in 0..<len(a), k2 in k1..<len(a) :: a[k1] <= a[k2]
ensures is_permutation(old(a), a)
*/
selection_sort :: proc(a: []int) {
	/* @Verif
	invariant forall k1 in 0..<i, k2 in i..<len(a) :: a[k1] <= a[k2]
	*/
	for i := 0; i < len(a); i += 1 {
		lowest := i
		/* @Verif
		invariant i <= lowest && lowest < j
		invariant forall k in i..<j :: a[lowest] <= a[k]
		*/
		for j := i + 1; j < len(a); j += 1 {
			if a[j] < a[lowest] do lowest = j
		}
		if lowest != i do swap(a, lowest, i)
	}
}
```

A single `@Verif` tag can introduce a multi-line block. The common clause keywords are `requires`, `ensures`, `invariant`, `decreases`, `use`, `label`, `ghost`, `trusted`, and `supposed`. Predicates and lemmas live in the same comment blocks:

```odin
/* @Verif
is_sorted :: pred(s) {
	forall i in 0..<len(s), j in i..<len(s) :: s[i] <= s[j]
}

total :: pred(a: []int, n: int) -> Zahl {
	0 if n <= 0 else total(a, n - 1) + a[n - 1]
}
*/
```

`old(x)` in an `ensures` refers to the value on entry; in a `requires` it is the same as `x`. A clause that odin-prover cannot model is reported as `not verified` or unsupported; it is never silently dropped.

## What it checks without being asked

- array and slice bounds, including sub-slices;
- signed and unsigned integer overflow and wraparound;
- division and modulo by zero, including `min(int) / -1`;
- nil pointer and invalid union access;
- `decreases` termination for loops and recursive predicates;
- `requires` of every called procedure;
- postconditions at every return, including early returns;
- loop invariants at entry, preservation, and exit;
- the relationship between a mutated slice and its `old` value.

The verifier also guesses loop invariants and strengthens them when a proof fails. `-inferred` prints what was found; `-annotate:dir` writes a copy of the code with the guessed invariants inserted.

## Feature catalogue

### Specifications in Odin, not a separate language

Contracts attach to real procedures with `@Verif`. No shadow model, no extracted language, no generated verification condition that the user edits. `.odin-prover` sidecar files are supported for keeping proofs out of production code, with hashes that detect drift when the target procedure changes.

### Predicates, lemmas, and proof structure

Recursive `pred` functions define mathematical helpers over slices, trees, lists, maps, and numbers. `lemma` procedures state reusable facts; `use` brings a proved lemma into a later proof. `trusted` marks an assumption that is not checked, and `supposed` marks a claim that is intentionally left open. Trusted clauses are the main soundness risk and are reviewed like code.

### Numbers with explicit semantics

odin-prover distinguishes what most verifiers blur:

- `int` behaves like Odin's machine integer, including overflow;
- `Nat` is an exact non-negative integer;
- `Zahl` is an exact integer;
- `Real` is an exact real, used to compare floating-point results with the formula they approximate.

This makes it possible to state both “the machine arithmetic wraps this way” and “the mathematical result is this”, and to prove the difference. Floats can carry relative error bounds; `test/toccata/log_sum_exp` proves a log-sum-exp error bound and `test/toccata/sterbenz` proves the exactness of Sterbenz subtraction.

### Data structures

Slices, arrays, maps, bit sets, bit vectors, strings/bytes, pointers, structs, unions, and recursive pointer structures are supported to varying degrees. `count_equal`, `is_permutation`, `is_sorted`, `is_disjoint`, and store/update facts are built in where possible, so common contracts do not need a library of axioms.

### Control flow

Odin's `or_else`, `or_return`, `or_break`, and `or_continue` are modeled by splitting execution at the point where the expression can fail. The tests in `test/control_flow/` cover value, status, named-result, triple-result, loop, and stale-result forms. Expressions that cannot be split without changing evaluation order are refused rather than approximated.

### Counterexamples, not just “failed”

- `-states` prints a state that the clauses allow, even if the code never reaches it;
- `-try` runs thousands of inputs and reports a clause-breaking input, without proving anything;
- `-run` executes a found example in real Odin and reports whether real Odin does the same;
- `-mutate` makes small code changes and reports which ones remain proved, exposing weak contracts;
- `-assumptions` removes each `requires` in turn and reports the ones the proof does not need;
- `-hints` finds invariants, assertions, `use`s, and labels the proof does not need.

A `wrong` verdict with a concrete input is more useful than a timeout, and the test suite is organized to preserve both.

### Speed and workflow

- one process per hard query, so a Z3 crash or hang does not kill the run;
- a proof cache keyed by the check, strategy, and code;
- parallel jobs (`-jobs`);
- `-stable:N` re-proves with different random seeds to find brittle proofs;
- `-checks` and `-times` expose where time went;
- `-attempts` shows which strategies were tried;
- `-schemas` and `-without` measure which guessing strategy earned its keep;
- `-record`/`-train` support learned strategy ordering, with deterministic fallback.

## Examples worth reading

| Path | What it demonstrates |
|---|---|
| [`test/selection_sort.odin`](test/selection_sort.odin) | Sortedness and permutation contracts for in-place sorting; two small invariants. |
| [`test/binary_search.odin`](test/binary_search.odin) | A `pred` for sortedness, a `decreases` clause, and a full not-found contract. |
| [`test/control_flow/control_flow.odin`](test/control_flow/control_flow.odin) | All four `or_*` forms, including named results and loops. |
| [`test/numbers/numbers.odin`](test/numbers/numbers.odin) | `int` overflow versus `Nat`/`Zahl` exactness; typed constants and conversions. |
| [`test/constants/constants.odin`](test/constants/constants.odin) | Typed constants, wrapping, enums, and `size_of`. |
| [`test/collections/bytes/`](test/collections/bytes/bytes.odin) | `core:bytes`-style byte-slice contracts, `#reverse for`, and five zero-invariant proofs. |
| [`test/collections/slices/`](test/collections/slices/slices.odin) | Generic `core:slice` contracts over `$T/[]$E`, five zero-invariant proofs. |
| [`test/toccata/sterbenz/sterbenz.odin`](test/toccata/sterbenz/sterbenz.odin) | Exact `Real` reasoning about a floating-point subtraction. |
| [`test/toccata/log_sum_exp/log_sum_exp.odin`](test/toccata/log_sum_exp/log_sum_exp.odin) | Relative error bounds for a nontrivial floating-point computation. |
| [`test/self_formalisation/leave_out_int/`](test/self_formalisation/leave_out_int/leave_out_int.odin) | odin-prover proving a pure kernel of its own test-choice logic, with dynamic slices. |
| [`test/logicgallery/`](test/logicgallery/README.md) | Ports of the DIADEM Logic Gallery: Bool/Formula/CNF/Set theory and Horn algorithms. |
| [`test/toccata/`](test/toccata) | Why3/Toccata ports: sorting, trees, graphs, arithmetic, base64, Sudoku, path resolution, and more. |
| [`test/why3/`](test/why3) | Insertion sort, merge sort, quicksort, binary trees, and permutation variants. |
| [`test/advent/`](test/advent) | Twenty-five Advent of Code solutions, used as realistic Odin code. |
| [`test/wrong/`](test/wrong) | Claims that must stay unproved. A `_wrong … proved` here is the most serious bug the suite can find. |
| [`test/old_in_requires/`](test/old_in_requires/old_in_requires.odin) | Regression for `old(x)` in a `requires` clause. |

The Toccata ports include honest failures, and they stay visible: `test/toccata/base64` proves 8/8 now, but its `decode` is still the slowest single check anywhere at about 17.6 s, and folders such as `schorr_waite`, `list_removal` and `linked_list_rev` are still open. Keeping the failures visible is part of the method.

## Test suite

```sh
./odin-prover test -all -no-cache -jobs:2 -times
sh playground/opus_codex/try.sh test/<folder>    # acceptance for one port
make wrong                                       # every _wrong claim must stay unproved
```

The last complete full-suite run is from 26 December, before the counting-sort replacement, the collections/bytes
migration and the whole Why3 gallery port; it is kept because it is the only whole-`test/` measurement that finished:

```text
217 files and 4 that they use (44 without clauses), 996 procedures and lemmas:
775 proved (21 if they terminate, 6 with axioms), 12 trusted, 2 supposed,
9 found, 207 not proved, 2 not verified
385.95 s, 19004 checks for 12482 lines, 30.9 s per 1000
```

That run had 207 unproved procedures; they are not all bugs. Some are hard quantifiers, some are unsupported Odin
features, and some are deliberately open research questions. What matters is that no `_wrong` procedure is proved,
and that every unsupported case is reported instead of approximated.

Since then `test/` has grown to 215 Toccata folders plus the Boldo, Logic Gallery, Advent, collections and
self-formalisation sets, and a whole-directory run of it is no longer a usable measurement: on 27 December a
`./odin-prover test -all -no-cache -jobs:4 -times` did not get past `test/numbers` in twenty minutes (it shared
the machine with another verification run, and the run's own output is block-buffered, so there is no progress
to watch). What is measured instead, per folder:

- `make wrong` exits 0 — no `_wrong` claim is proved, with examples and with `-without:examples,lemmas`;
- all 170 folders that carry a `FRICTIONS.md` were re-run with `-no-cache`; 9 of them now prove completely and
  3 notes were deleted because nothing was left in the way (see
  [HISTORY/FRICTIONS-THAT-ARE-GONE.md](HISTORY/FRICTIONS-THAT-ARE-GONE.md));
- the slowest single checks are `test/toccata/base64` `decode` at about 17.6 s, and two folders that reach no
  verdict in 400 s (`snapshotable_trees`, `verifythis_2021_shearsort_modified`);
- `test/advent` is 54/54 proved at 1.0 s per 1000 lines, `test/resolution` 365 lines at 0.3 s per 1000.

Acceptance is stricter than “it proves”:

1. the Odin program must run;
2. the normal proof run must prove every intended true procedure;
3. every `_wrong` procedure must be unproved;
4. the strict run must not prove a `_wrong` procedure.

`-without:examples,lemmas` is a trap for false proofs, not a requirement for a true theorem. A true theorem may legitimately need its named helper lemmas; see Opus O-013 in `playground/opus_codex/opus.md`.

## Current status and limitations

- **100% vibecoded and recreational.** Treat every result as a hypothesis.
- **Not all of Odin is modeled.** Unsupported syntax must be refused, not guessed. The roadmap is in [`playground/ROADMAP_NOTES.md`](playground/ROADMAP_NOTES.md).
- **No concurrency model.** Races, atomics, and shared-memory protocols are outside the current semantics.
- **No NaN or infinity reasoning.** Float contracts assume finite values within stated bounds.
- **No guarantee of termination of the verifier itself.** A hard query can consume its budget or time out.
- **The suite is not green, and there is no single number for it.** The 26 December run left 207 procedures
  unproved; today `test/` is 215 Toccata folders plus the other sets, the exit status is nonzero by design, and
  the unit of measurement is one folder, not the whole directory (see [Test suite](#test-suite)). The target is
  fewer handwritten clauses and faster proofs, not a cosmetic green run.
- **Trusted clauses are unchecked.** They are the most likely place for a false result to hide.
- **Two former defects are closed:** the `unable to insert into a map` panic (the cause was a map header shared with a copy in `borrowed_type_names`; `maps_test.odin` pins it) and the ten bit-vector shift errors (their reproducers no longer exist, and `make wrong` is green in all three modes). The fresh-`HOME` strict timeout is still open. Details are in [HISTORY/FRICTIONS_AND_FIXES.md](HISTORY/FRICTIONS_AND_FIXES.md).
- **The friction logs are audited, not trusted.** Every folder that carries a `FRICTIONS.md` is re-run against the current binary before its note is believed; [HISTORY/FRICTIONS-THAT-ARE-GONE.md](HISTORY/FRICTIONS-THAT-ARE-GONE.md) holds the result of that pass, including the frictions that turned out to be gone (writing a field through a parameter pointer, `~x`, enum members in a `pred`, `&=`/`~=`, `decreases` on `u64`, `--help`, `-assumptions`).

## Repository map

```text
.
├── *.odin                  verifier source
├── built_in.odin-prover         built-in predicates and facts
├── z3/                     bundled Z3 binding and library
├── test/                   executable evidence: proofs, ports, and false claims
├── playground/             experiments, agent logs, audits; no binaries since 27 December
├── HISTORY/                durable research history, friction audits, cleanup record
├── REPORT.md               broad project report
├── DATA_ORIENTED_PLAN.md   performance experiment and its conclusion
└── .gitignore              build output: /odin-prover and *.dSYM/
```

Start with [HISTORY/README.md](HISTORY/README.md), then [HISTORY/WHAT_WORKED.md](HISTORY/WHAT_WORKED.md) and [HISTORY/WHAT_DID_NOT_WORK.md](HISTORY/WHAT_DID_NOT_WORK.md). [HISTORY/STATE-2026-12-27.md](HISTORY/STATE-2026-12-27.md) says what passes right now. If you are porting an example, read [HISTORY/PORTING_PLAYBOOK.md](HISTORY/PORTING_PLAYBOOK.md) first, and if you are about to believe a `FRICTIONS.md`, read [HISTORY/FRICTIONS-THAT-ARE-GONE.md](HISTORY/FRICTIONS-THAT-ARE-GONE.md).

## License and provenance

This is a personal research project. The Odin compiler, Z3, Why3, Toccata examples, and Odin's `core:` library retain their own licenses and provenance; see the source headers in the relevant files. Do not assume this repository's experiments are redistributable without checking the originals.

If you find a false proof, preserve the smallest reproducer before fixing it. That is the most valuable contribution this project can receive.
