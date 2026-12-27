> **DISCLAIMER: This project is 100% VIBECODED. It was built for recreational purposes during vacations. It is experimental, unfinished, and not suitable for production, safety-critical, security, academic, or commercial use. Do not rely on its proofs without independent review.**

# odin-prover

odin-prover is an experimental verifier for [Odin](https://odin-lang.org/). It reads ordinary `@Verif` comments next to ordinary Odin code, executes each procedure symbolically, and asks Z3 whether every contract, loop invariant, index bound, overflow, division, nil access, and termination obligation holds. When a proof fails it tries to show a concrete counterexample, and it can run that example in real Odin.

The goal is to verify Odin with **as few handwritten clauses as possible** in about **1 second per 1000 lines**. On 28 December 2026 the installed binary proves `collections` in 2.19 s for 843 lines and `collections` plus its own kernel together in 5.07 s for 13,638 loaded lines (0.4 s per 1000, see [Test suite](#test-suite)); the numbers move with the machine and with what counts as a line, and the [focused kernel measurements](HISTORY/KERNEL-2026-12-27.md) are the reference for the individual packages. A single invocation can combine files and directories, for example `./odin-prover collections odin-prover_formalisation -all -no-cache`.

This repository is also a research log. The history of what worked, what failed, and why is in [HISTORY/](HISTORY/README.md). Two pages there are worth knowing before you trust a `FRICTIONS.md`: [FRICTIONS-THAT-ARE-GONE.md](HISTORY/FRICTIONS-THAT-ARE-GONE.md) lists every recorded friction that has been re-checked and no longer exists, and [CLEANUP-2026-12-27.md](HISTORY/CLEANUP-2026-12-27.md) records what was removed from the repository and where its conclusions went.

No build output is tracked: `make` writes `./odin-prover` and its dSYM at the root, and `.gitignore` keeps both out of git. The proof files (`built_in.odin-prover`, `collections/**/*.odin-prover`, `odin-prover_formalisation/*.odin-prover`) are source and stay tracked.

## Build and run

Requires a recent Odin compiler and Z3 (developed against **Z3 5.1.0**; other versions are untested).

```sh
make                 # debug build, faster to compile
make release         # optimised build
./odin-prover -help
```

`make` builds `./odin-prover` and signs it on macOS; both the binary and its dSYM are in `.gitignore`.

### Z3: what the build needs and how it finds it

`z3/z3.odin` links Z3 statically (`foreign import z3 "libz3.a"`), so the build needs a `libz3.a`
reachable as **`z3/libz3.a`**. The tracked `z3/libz3.a` is a symlink to one machine's install and is
broken on every other machine, so `make` runs a `z3-check` step before compiling:

1. if `z3/libz3.a` already resolves (file or working symlink), it is used as is;
2. otherwise `make` searches the usual install locations — a `z3-*` folder under
   `/usr/local/Paquets`, Homebrew (`/opt/homebrew/opt/z3/lib`, `/opt/homebrew/lib`), `/usr/local/lib`,
   MacPorts (`/opt/local/lib`), `/usr/lib`, `~/lib` — and **symlinks the first `libz3.a` it finds**
   into `z3/`;
3. if nothing is found, `make` stops with a message and nothing builds.

To install Z3 yourself, download a release from <https://github.com/Z3Prover/z3/releases> (the binary
packages ship `bin/libz3.a`), then either copy or link it into place:

```sh
cp /path/to/z3/bin/libz3.a z3/libz3.a     # or:
ln -s /path/to/z3/bin/libz3.a z3/libz3.a
```

or point the build straight at it: `make Z3_CANDIDATES=/path/to/libz3.a`.
On Homebrew, `brew install z3` lands in `/opt/homebrew/opt/z3/lib`, which the search already covers.
`make z3-check` runs the search on its own, without compiling.

Two things worth knowing:

- Relinking `z3/libz3.a` shows up as a modified file in `git status`, because the symlink is tracked;
  the link target is machine-local, so that is expected. To stop tracking it:
  `git rm --cached z3/libz3.a` and add `z3/libz3.a` to `.gitignore`.
- A manual build (`odin build . -extra-linker-flags:"-lc++"`) bypasses `make`, so it needs
  `z3/libz3.a` to resolve first — run `make z3-check` or create the link yourself beforehand.

A manual build, once Z3 is in place:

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
- the relationship between a mutated slice and its `old` value;
- aliasing between slice parameters: writing an element of one while another may overlap it needs
  `requires is_disjoint(a, b)`, and only when the other slice's elements can still be observed (read after the
  write, or named in a clause) — a length-only or unused peer no longer has to be separated.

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

Slices, arrays, maps, bit sets, bit vectors, strings/bytes, pointers, structs, unions, and recursive pointer structures are supported to varying degrees. A record may carry a slice field as long as the field itself is opaque: its scalar fields can be read and the record takes part in a proof, but reading *through* the slice field is refused with the name of the field (see [`review/mistral_guards/`](playground/opus_codex/review/mistral_guards/README.md)). `count_equal`, `is_permutation`, `is_sorted`, `is_disjoint`, and store/update facts are built in where possible, so common contracts do not need a library of axioms.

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

Use `-budget:3000` to limit a full proof search to about 3,000 ms of combined
solver work. The default is 60,000 ms. `-budget:0` disables the aggregate limit.
Running workers count separately. Loading, waiting for workers and other procedures
can add elapsed time. A budget stop reports `STOPPED`, leaves the result unproved
and skips caching that result.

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
| [`test/toccata/koda_ruskey/`](test/toccata/koda_ruskey/koda_ruskey.odin) | A `trusted` recursive decomposition: what `trusted` buys, and what the aliasing rules need around it. |
| [`playground/opus_codex/review/mistral_guards/`](playground/opus_codex/review/mistral_guards/README.md) | Executable guards for the boundary of a record that holds a slice, and for interval containment (`contains`, `within`, transitivity, and one deliberate overflow). |
| [`test/logicgallery/`](test/logicgallery/README.md) | Ports of the DIADEM Logic Gallery: Bool/Formula/CNF/Set theory and Horn algorithms. |
| [`test/toccata/`](test/toccata) | Why3/Toccata ports: sorting, trees, graphs, arithmetic, base64, Sudoku, path resolution, and more. |
| [`test/why3/`](test/why3) | Insertion sort, merge sort, quicksort, binary trees, and permutation variants. |
| [`test/advent/`](test/advent) | Twenty-five Advent of Code solutions, used as realistic Odin code. |
| [`test/wrong/`](test/wrong) | Claims that must stay unproved. A `_wrong … proved` here is the most serious bug the suite can find. |
| [`test/old_in_requires/`](test/old_in_requires/old_in_requires.odin) | Regression for `old(x)` in a `requires` clause. |

The Toccata ports include honest failures, and they stay visible: on 28 December all 8 procedures of `test/toccata/base64` prove, but its `decode` still takes 13.76 s on its own, and folders such as `schorr_waite`, `list_removal` and `linked_list_rev` are still open because Odin writes a field through a local pointer, which is refused rather than guessed. Keeping the failures visible is part of the method.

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

Since then `test/` has grown to 211 Toccata folders plus the Boldo, Logic Gallery, Advent, collections and
self-formalisation sets (250 directories in all), and a whole-directory run of it is no longer a usable
measurement: on 27 December a `./odin-prover test -all -no-cache -jobs:4 -times` did not get past
`test/numbers` in twenty minutes, and with `-budget:3000` a later sweep still exceeded 220 s of harness time.
What is measured instead is each package on its own. On 28 December 2026, with the installed `./odin-prover -all
-no-cache -jobs:8`:

| Input | Lines it reports | Time | Seconds per 1000 | Result |
|---|---:|---:|---:|---|
| `collections` | 843 | 2.19 s | 2.6 | 133 proved, 13 trusted |
| `odin-prover_formalisation` | 12,795 | 3.85 s | 0.3 | 55 proved, 2 trusted |
| both in one run | 13,638 | 5.07 s | 0.4 | 184 proved, 13 trusted |
| `test/logicgallery` | 1,047 | 0.91 s | 0.9 | 80 proved |

The line counts do not mean the same thing in each row: the kernel row counts whole files that contain the
selected procedures, most of which carry no contract. So the per-line figure tracks a stable workload over time
and does not predict the cost of one particular proof. A per-folder picture:

- `make wrong` exits 0 on 28 December 2026 — `test/wrong` is 296 procedures in three modes, and no `_wrong`
  claim is proved in any of them: normal gives 143 counterexamples, 100 not proved and 5 unsupported, and the two
  strict modes leave 243 and 242 unproved;
- 168 folders under `test/` carry a `FRICTIONS.md`; 9 of them now prove completely and 3 notes were deleted
  because nothing was left in the way (see
  [HISTORY/FRICTIONS-THAT-ARE-GONE.md](HISTORY/FRICTIONS-THAT-ARE-GONE.md));
- the slowest packages are `test/toccata/mergesort_array` (24.31 s for 210 lines, 115.8 s per 1000, 2 proved and
  6 not proved) and `test/toccata/knuth_prime_numbers`, which needs minutes; both are bounded by `-budget:3000`;
- `test/advent` is 54/54 proved but not cheap: 13.39 s for 912 lines (14.7 s per 1000) in this run, against
  8.05 s in Codex's run the day before, so one figure there is noise; `test/resolution` is 39/39 in 0.43 s for
  365 lines (1.2 s per 1000).
- the 1 s per 1000 ambition is met by the kernel (0.3 s per 1000) and the Logic Gallery (0.9), and not by
  `collections` in this run (2.6, against 1.01 the day before, which reported 627 lines for the same proofs
  rather than 843 — mostly what counts as a line, plus machine load), nor by the ports that use exact real
  arithmetic or heavy quantifiers: `mergesort_array` is 115.8 s per 1000.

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
- **Termination of the verifier is bounded, not guaranteed.** `-budget:3000` returns a `STOPPED` result instead of
  hanging: `test/toccata/mergesort_list`, whose `merge_aux` never returned on 27 December, now finishes the whole
  folder in 3.43 s with `merge_aux` stopped at 3.37 s, and a stopped search is retried on the next run. Codex
  measured every directory of the slow set at under 11 s with that budget. Without a budget, a hard query can
  still take minutes.
- **The suite is not green, and there is no single number for it.** The 26 December run left 207 procedures
  unproved; today `test/` is 211 Toccata folders plus the other sets, the exit status is nonzero by design, and
  the unit of measurement is one package or one folder, not the whole directory (see [Test suite](#test-suite)).
  Nothing is green by hiding an obligation: a refused construct is reported as `not verified` with its reason,
  and a `WRONG` keeps its counterexample. The target is fewer handwritten clauses and faster proofs, not a
  cosmetic green run.
- **Trusted clauses are unchecked.** They are the most likely place for a false result to hide.
- **Five former defects are closed:** the `unable to insert into a map` panic (the cause was a map header shared with a copy in `borrowed_type_names`; `maps_test.odin` pins it), the ten bit-vector shift errors (their reproducers no longer exist, and `make wrong` is green in all three modes), and the three slice/`trusted` defects of 27 December: a `trusted` procedure was reported `not verified` because the `is_disjoint` gate ran before the `trusted` return, the gate demanded separation for a slice nobody reads, and the message named the innocent slice first. The trace is in [HISTORY/LLDB-TRACE-2026-12-27.md](HISTORY/LLDB-TRACE-2026-12-27.md), the fix in W5 of [HISTORY/NOT-GREEN-2026-12-27.md](HISTORY/NOT-GREEN-2026-12-27.md). `test/toccata/koda_ruskey` went from `1 not verified` to `2 proved, 2 trusted` with no change to the port. The fresh-`HOME` strict timeout is still open.
- **The compiler still warns about five possible stack references** in clause evaluation (`Scope.result` and
  `Scope.outer` pointing into the frame). They are analysed as false positives in W5.4 of
  [HISTORY/NOT-GREEN-2026-12-27.md](HISTORY/NOT-GREEN-2026-12-27.md), and nobody has yet silenced them.
- **The claims about the tool itself are checked by scripts, not by reading.** Three harnesses run against a
  build, all in [`playground/opus_codex/review/`](playground/opus_codex/review): `check_collections.py` (names,
  verdicts and notes of the collection proofs, including a path with `..` and a single selected file),
  `check_kernel.py` (the kernel guards, `-budget`, and the false claims) and `check_mistral_guards.py` (slice
  fields in read-only records and interval containment). Each guard is also executable with `odin run`.
- **The friction logs are audited, not trusted.** Every folder that carries a `FRICTIONS.md` is re-run against the current binary before its note is believed; [HISTORY/FRICTIONS-THAT-ARE-GONE.md](HISTORY/FRICTIONS-THAT-ARE-GONE.md) holds the result of that pass, including the frictions that turned out to be gone (writing a field through a parameter pointer, `~x`, enum members in a `pred`, `&=`/`~=`, `decreases` on `u64`, `--help`, `-assumptions`).

## Repository map

```text
.
├── *.odin                  verifier source
├── built_in.odin-prover         built-in predicates and facts
├── z3/                     Z3 binding (z3.odin) + machine-local libz3.a link; see "Z3" above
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
