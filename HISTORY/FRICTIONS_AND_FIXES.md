# Frictions and fixes

This is the durable incident log. It is chronological but searchable by symptom. Raw logs are referenced when they still exist; archived paths are under `playground/logs/archive/2026-12-26/`.

## 24 December — unsoundness found before it could hide

### Three false proofs

Three ways in which false statements were proved were found and closed:

- **Z3 5.1 recursive-function bug:** with `forall`/`exists` inside a recursive function, `different({1,2},2)` could be proved both 1 and 2. Such expressions were made functions of their own. Seven predicates in `test/` used that shape; all remained proved after the fix.
- **`Zahl` lemma used for `int`:** `x + x > x` is true over exact integers and false for machine `int` wraparound. `use` incorrectly instantiated it for `int`.
- **`Zahl` pred calculated like `int`:** a pred with a `Zahl` parameter could be evaluated with machine overflow if given an `int`; the clause then said less than written.

### Counterexample and parser bugs

- After an index-out-of-bounds or nil access, odin-prover continued calculating, producing examples about paths that had already stopped.
- A clause cut off mid-expression, such as `ensures x ==`, crashed the parser. This mattered for `-watch`; 200 randomly truncated clauses became a regression test.
- An invariant could be lost by one millisecond: it took 59 ms with a 60 ms budget. Proved-before checks now get more time.
- `Error: invalid pattern` when one `if` branch was only a variable; that variable alone became a pattern Z3 could not search for.

### Trusted-contract mistakes

The audit found trusted promises that were too strong:

- `worth` in alpha-beta had a false trusted promise;
- binary search could return 77 for “not found”;
- register allocation did not explicitly promise it only used available registers.

Lesson: trusted clauses are not checked; they need the same mutation and runtime scrutiny as proofs.

## 25 December — slices, arithmetic, floats, collections

### Corrected slice and arithmetic facts

- A fact about `a[m:n]` after a store lost the condition that the store was outside the range.
- `not (a == b)` for whole numbers was read as “at least two apart” in product reasoning.
- `x << n` of an `int` in a clause did not overflow as in Odin.

A regression was added to each of 465 theorems: append `ensures 1 == 2`, one at a time. None was proved; 208 were refused, 252 had no answer in 12 s, and 5 could not be tried this way.

### Real-Odin evidence

80 procedures with a random mistake were checked with `-run`: 77 examples could be tried and all 77 did in real Odin what the formal example said. The remaining examples concerned invariants or a broken `requires`, which a normal run does not display. `-try` found 4 of 6 seeded bugs in 603 ms; formal proof caught a binary-search overflow that 20,000 random runs missed.

### Collections and self-formalisation

The `core:` and self-formalisation sweep produced both proofs and high-value failures:

- `core:slice` procedures `length`, `is_empty`, `first`, `last`, `fill`, `linear_search`, `contains`, `prefix_length`, `suffix_length` proved with zero manual invariants after crash fixes;
- `core:bytes` `equal`, `has_prefix`, `has_suffix` proved;
- `core:strconv/decimal` `trim`, `assign`, `set` proved;
- odin-prover's own `leave_out_int` proved with zero manual invariants;
- odin-prover's own `interval_add_sound` was **WRONG** on sentinel intervals; that is a real edge-case discovery, not a verifier failure;
- `line_in_file` was **WRONG** without a nil guard.

The false-positive `is_disjoint` requirement on read-only slice procedures and the `[]$T + append(&kept, ..without)` SIGSEGV were subsequently fixed.

### Reals and floats

Exact `Real` plus bounded rounding errors made a nontrivial floating sum contract practical. The limitation remains: no NaN examples, no claim when a float becomes too large.

## 26 December — control flow, semantic audits, and ports

### F1/F2 control flow

`or_else`, `or_return`, `or_break`, and `or_continue` were implemented with tests first. The first F2 implementation cloned statements and desugared them into ordinary declarations and `if`/`return`/`break`/`continue`; it passed 22 positive proofs, 17 false claims stayed unproved, and all 72 type-audit verdicts passed. It refused six shapes conservatively: conditional `&&`/ternary, call order, compound assignment, assignment LHS, and mutation of an earlier residual read.

Opus later replaced F2 with a 40-line state-splitting implementation. During the comparison, three false proofs were found, two of them old. They are in `test/wrong/control_flow/order.odin`. The lesson is more important than the code: when execution moves into the middle of an expression, ask about evaluation order, copy semantics, and whether the expression runs at all.

### Typed constants, conversions, shifts

The type audit grew to 72 verdicts. Fixes and tests covered:

- typed constants keeping their type (`X: u8 : 200`, wrapping to 44);
- `int`/`Nat`/`Zahl` conversions at lemma boundaries;
- negative division and modulo, `min(int) / -1`, `abs(min(int))`;
- shifts near the top bit, typed and untyped distances;
- `rune` defaults and enum-like backing values;
- `lookup` in a bit set, composite constants, and `size_of`.

All 72 verdicts passed after the fixes. See `playground/type_audit/`.

### Counting sort

The full story is in [WHAT_DID_NOT_WORK.md](WHAT_DID_NOT_WORK.md) and [PORTING_PLAYBOOK.md](PORTING_PLAYBOOK.md). The durable outcome:

- the reduced straight-line `[0,1,0]` harness proved quickly but was only concrete evidence;
- the modular normal proof reached **11/11**, including both full generic contracts, at about 7.3–7.5 s of work;
- Opus clarified that strict `-without:examples,lemmas` is not required for a true theorem; it is for exposing false lemmas in `test/wrong`;
- the generic `counting_sort_min_fast` proof is integrated in `test/toccata/counting_sort`, replacing the concrete harness.

### `old(x)` in `requires` — fixed

Symptom:

```text
it couldn't be tried: Odin says: Undeclared name: ff_old_a
```

Two generated-run paths were involved:

1. wrapper `requires` checks were emitted before the clone declaration;
2. candidate-input test generation used `old(x)` without a clone.

A first reorder fixed only the wrapper and exposed the test path. Final fix:

- `code_of_clauses.odin` maps `old(x)` directly to `x` inside `requires` (pre-state equals current value);
- `runs.odin` sets `in_requires` while generating wrapper entry checks;
- `write_test` clears stale old names.

Regression tests:

- `test/old_in_requires` — true, **proved**, strict clean;
- `test/wrong/old_in_requires.odin` — false, **WRONG** normally and unproved strictly.

Full test after the fix: 217 files, 996 procedures/lemmas, 775 proved, 207 not proved, 2 not verified, 9 found, no `_wrong … proved`. New positive test proves in 580.9 ms in the full run.

### Bit-vector errors — localized to the strict/examples-off path, closed 27 December 2026

Ten errors in the old wrong-folder run were localized by focused procedure runs:

- `typed4_wrong` (2 errors, 91.4 ms);
- `power_wrong` (4 errors, 110.5 ms);
- `one_bit_wrong` (4 errors, 75.3 ms).

New refinement: the errors happen only under `-without:examples`. With examples on, `typed4_wrong` is a clean `WRONG` (`with n = 0, it returns 0`, 1.17 s); with `-without:lemmas` it is also clean. Under `-without:examples`, `-log-z3` shows only `(assert true)` and `(check-sat)` before `Error: bit-vector size must be greater than zero`. So the zero-width construction is in the examples-disabled path, not in the ordinary proof formula. It does not produce a false proof; it turns a would-be counterexample into `NOT PROVED` plus a crash note. **O-014 says these `-without:examples` bit-vector errors are fixed in the sources, with no release yet.** Four other shift procedures hit a 20-second no-verdict timeout.

**27 December 2026:** the three reproducers (`typed4_wrong`, `power_wrong`, `one_bit_wrong`) no longer exist — `test/wrong` was reorganised — and `make wrong`, which runs `test/wrong` three times (all, `-without:examples`, and `-without:examples,lemmas`) with `-no-cache`, exits 0: not one false claim is proved in any of the three modes. The ten errors cannot be reproduced without the old files, and the check that matters, "no false proof", is green.

### Map panic — reproduced, closed 27 December 2026

Three lines appear around slow primitive-recursion work and in counting-sort diagnostics:

```text
base/runtime/dynamic_map_internal.odin(380:4) panic: unable to insert into a map
```

The panic occurs outside counting sort as well. It did not produce a false proof. Candidate causes, none established: concurrent map access, failed growth, corrupted key/hash, or a runtime bug. Preserve one raw log until fixed.

**27 December 2026: closed.** The cause was `borrowed_type_names`, which returned a *copy of the map header* rather than a copy of the map: `base/runtime/dynamic_map_internal.odin` rehashes into new buckets and frees the old ones, so a second header over the same buckets is a use-after-free, and the insert into it is what panicked. It copies the map now, three tests in `maps_test.odin` pin the behaviour of Odin map headers, and `odin test .` is green (6 tests). The panic has not been seen again in any run since, including the 170-folder sweep on 27 December.

### Fresh-HOME strict timeout — still open

A direct strict run with normal `HOME` finished in 21.73 s with 7 proved/4 not; a fresh-HOME run produced no verdict in 90 s. `try.sh` uses a fresh `HOME`. `-no-cache` was set in both. The cause is not established; record `HOME` with every timing.

## Current status after this history was written

- Nine Toccata ports are fully accepted; counting sort has the 11/11 generic proof ready for normal integration per Opus.
- F2 is superseded by Opus's state-splitting implementation.
- `old(x)` in `requires` is fixed with regression tests.
- The 72-verdict type audit passes.
- Full `test/` is not green because some claims remain unproved by design; no `_wrong` claim was proved.
- Open issues to preserve: map-insertion panic, fresh-HOME strict timeout, and any `odin-prover-f2` false proofs that disappear with the next accepted binary. The ten `-without:examples` bit-vector errors are fixed in the sources per O-014, but not released yet.

## Logic Gallery port — beginning

Source: <https://release.di.ubi.pt/diadem/logicgallery/>. The full local incident log is
[`test/logicgallery/FRICTIONS.md`](../test/logicgallery/FRICTIONS.md); this is the durable summary.

The gallery has three supporting theories (`booltheory`, `formula`, `setstheory`) and three
algorithms (`cnf`, `hornify`, `horn`). The port uses a concrete `bool` model, `[]bool` assignments,
and tagged pointer structs instead of Why3’s by-value algebraic datatypes.

What already works: `booltheory` 9/9; `formula` 8/8 with two termination caveats;
`setstheory` 4/4; CNF constructors and `implication_free`; Hornify `flatten_clause`; Horn
constructors/conversion. The local `main` exercises formula evaluation, all eight assignments
through CNF conversion, Hornify, rejection of a two-positive clause, and satisfiable/unsatisfiable
Horn examples.

New frictions found:

- a boolean result cannot be compared with `nil`;
- shifted-slice quantification produced a false contract (specification bug caught by odin-prover);
- recursive pointer ADTs need explicit `well_formed_*` preconditions or odin-prover finds nil-child
  counterexamples;
- `decreases size(phi)` does not justify recursion through a synthesized constructor, and
  mutual `to_nnf`/`to_nnf_negated` recursion is not accepted;
- `^bool`, `[dynamic]T` fields, and fixed arrays of structs as struct fields are unsupported;
- a constructor contract that says only `result.kind == ...` does not imply `result != nil` to
  the caller;
- the hard recursive CNF transformations take 40–60 s each and are not proved yet;
- the full folder run exceeds 60 s, so focused `-only` runs are the current method;
- `T_CPS` and `T_Defunctionalized` are not ported: the first needs procedure-typed parameters,
  the second duplicates the algorithm with continuation ADTs;
- `horn_satisfiable` is executable and bounded by 64 rounds but has no formal postcondition yet.

Do not call the Logic Gallery port complete until those gaps are either proved or explicitly
accepted as executable-only.

## Core collection against the current tree

Built the current source to `/tmp/odin-prover-mistral-new` because no `./odin-prover` existed. Full
`collections/core` run:

```text
22 files, 64 procedures and lemmas: 49 proved, 13 trusted, 2 not verified
2.73 s, 1654 checks for 373 lines, 7.3 s per 1000
```

Strict `-without:examples,lemmas` has the same counts. `try.sh` reports 49 right and proved,
0 false, with only `_unix_type_bits` and `_dos_attributes_from_unix` unproved. The old
`odin-prover-f2` gives identical verdicts, so the current build is not a semantic improvement for this
collection.

The 13 trusted assumptions are the four `core:math/bits` u64 operations, the four floating-point
math models, two rand range procedures, `core:slice.swap`, and the two `core:slice/sort`
procedures. The two unverified archive procedures are blocked by `Entry_Type :: enum u8`, which
is reported as `the type 'Entry_Type' isn't supported`; an isolated `enum u8` probe proves, so the
blocker is in the archive package context rather than enum backing types in general.

Details: [`collections/FRICTIONS.md`](../collections/FRICTIONS.md) and
[`evidence/2026-12-26-core-collection-current-tree.md`](evidence/2026-12-26-core-collection-current-tree.md).

## S2, 2026-12-26: the examples are true, the choice of example is the problem

Full audit: `playground/mistral/s2_examples/FRICTIONS.md`, evidence in
`evidence/2026-12-26-s2-examples.md`. Thirty small wrong programs, 33 `WRONG`
verdicts, every one replayed in real Odin and every clause broke. No false
example.

Open, in order of cost:

1. A procedure that assigns a parameter breaks the generated example library.
   The error names the generated file (line 778 of a 299-line source), no
   procedure, and silently disables the examples of the whole file. This is a
   correctness-of-feedback problem even though no proof is wrong.
2. Clause overflow is reported as a wrong program, without the body's overflow
   note.
3. The printed return of an overflowing body is the wrapped value; a debug Odin
   build panics. The output should say which one it means.
4. No shrinking: huge numbers and empty slices are chosen where small ones
   would do.
5. `1 more check of X isn't proved` does not say which check.
6. Summary says `not proved` where every verdict is `WRONG`.

Fixed on my side while doing this: two contracts of mine were too weak
(`search`, `average_of`) and one needed `is_disjoint`. They are not tool bugs
and were corrected before the table was made.

## S1, 2026-12-26: nine false lemmas were proved

Full audit: `playground/mistral/s1_lemmas/FRICTIONS.md`, evidence in
`evidence/2026-12-26-s1-false-lemmas.md`. Forty false lemmas, witnesses in real
Odin: 24 `WRONG` (all confirmed), 7 with no example, 9 **proved**.

1. Six NaN lemmas are proved. Four of them (`x == x`, `x < 1 || x >= 1`,
   `abs(x) >= 0`, `x <= y || y <= x`) carry no note at all, because the note
   depends on what the proof used rather than on the theorem's types.
2. Two enum lemmas are proved: `k == Kind.A || k == Kind.B` is false for
   `Kind(2)`, a legal Odin value.
3. `v == v` on `union{int,string}` is accepted and proved, although Odin rejects
   `==` on a union.
4. Seven false lemmas get no example, all of them because the generator never
   tries the type's edges: NaN, the full bit set, `n = 63`, `1e17`, a map with
   `12345` in it.
5. `~` on a bit set is refused without naming the operator, unlike `>`, `<`,
   `int`, `size_of`, `in` and `len`, which all name it.

The `WRONG` examples remain trustworthy: 24 of 24 matched real Odin.

## M1, 2026-12-27: `-json` on stdout, everything else on stderr

`-json` had a document but the rest of the tool did not agree with it: the log
was dropped rather than redirected, `-h` printed usage to stdout, a missing file
produced an empty stdout with exit 1, and `-attempts` and `-train` printed to
stdout without going through the log at all.

Now `human_out` is stderr in JSON mode and every human write uses it; the report
is the only write to `os.stdout`. A missing file gets a document with `error`
and `proved: false`. `write_report` no longer reads `sections[0]` before any
section exists.

Evidence: `evidence/2026-12-27-m1-json.md`, checks in
`playground/mistral/m1_json/`. 21 of 21, plus `check.sh` and `try.sh`.

## M3, 2026-12-27: `-only` reports only what was asked about

`-only:NAME` chose the work and left the report alone: seven lines and
`7 proved` for a one-procedure question. The filter now decides the lines and
every counter, so the file line, the summary and JSON agree; what the chosen one
relies on is proved but not printed. Also fixed: the chosen line is printed
without `-all`, files with nothing chosen print no header, and a misspelled
`-only` name exits 1 instead of 0.

Evidence: `evidence/2026-12-27-m3-only.md`, checks in
`playground/mistral/m3_only/` (13 of 13). One disagreement is external:
`type_audit` now sees `_wrong` procedures as `wrong`, which comes from
`explain.odin`/`runs.odin` changing in the same window (K8 there).

## M5, 2026-12-27: `WRONG` without parameters says what it returns

A procedure without parameters reported which clause broke but not the value
that broke it, because `if one.input != ""` guarded the input and the result
together. `it returns 3` is printed on its own now, and a break before the
return does not claim a result. `report_endless` had the same condition inside a
format string.

Evidence: `evidence/2026-12-27-m5-no-parameters.md`, checks in
`playground/mistral/m5_no_params/` (9 of 9).

## Corrections after O-015, 2026-12-27

- **S2 F4 was wrong**: Odin wraps on overflow in every build (default, `-debug`,
  `-o:none`, `-o:speed`, `-vet`). The run I had seen stop was a bounds check.
  The replay does not need `-o:speed`; the S2 documents say so now.
- **S1's union claim was wrong**: Odin compiles `v == v` for
  `union {int, string}`. That lemma was a true statement, so it was replaced by
  `v != nil`, which is false for a zero union.
- **S1's enum finding is now a documented model decision**: a value of an enum
  type is one of its members; `Kind(n)` is accepted only for a member's number.
  `int(k)` works, and `int(Kind.A)` is 1.
- **Floats carry the assumption everywhere**: `if no float is NaN or infinite`,
  on every result about a float, instead of "if no float gets too big" on some.
- **The seven examples without one** (S1): six now have one. `x / x == 1` needs
  `x = 0`, which the float runs still do not try.
- **S2's findings**: parameter assignment, `wrong` counted apart, clause
  overflow, smaller examples, non-empty slices, and a named clause in
  `1 more check` are all fixed.

## Self-verification, 2026-12-27: two bugs that only odin-prover's own source could find

Started by asking odin-prover to prove something about `odin-prover_formalisation/` — the
same repository that the verifier is built from. It found what no folder in
`test/` could, because there the verified package *is* the package of
`running/support.odin`.

### `FF_Place` declared twice

```
libraries.odin:303: Redeclaration of 'FF_Place' in this scope
```

`libraries.odin` declares `FF_Place`, `FF_Report` and `Explore` to read the
report of a run through the dynamic library, and `support.odin` brings its own
copies into the same generated package. Only the layout crosses that boundary,
never a name, so the support library now says `FF_Where_it_broke` and
`FF_Broken_Report`, and `libraries.odin` carries a comment that its two names
mirror them. The wider rule, which is still open: every top-level name of
`running/support.odin` is a name that a verified package may not use, and that
only shows up when a run library has to be built at all — `core.odin-prover` proved
everything from clauses, so no library was ever made and the bug waited.

### `ff_length` around the allocator of a `make`

```
ff_support.odin(640:14) Error: Cannot convert untyped value '1 << 16' to 'Allocator'
```

`make([dynamic]^Type, permanent_allocator)` has an allocator where a length is
expected, and `write_calculations` wrapped every argument after the type. The
error points into the support library, where `piece_at` finds no piece, so
nothing could be turned off and the library never built — the worst shape of
failure, because it repeats a full rebuild per round and never says which line
of the verified source is at fault. `ff_length` now does its check only
`when type_is_integer(T)`.

Same build, three more shapes of the same kind (all recovered from by turning
pieces off, one rebuild each): a generic `ff_sub` around an untyped constant in
a struct literal (`{-1 << uint(type.length - 1), ...}`), `defer ff.depth -= 1`
after a diverging call, and `ff_enter()` in a procedure without a `context`.

### What proves now

`core.odin-prover` 7/7 (0.9 s per 1000, the best number in the project),
`numbers.minus` 5 clauses in 110 ms, and `limits.odin-prover` — five targets that
fail on purpose, one per missing feature: F12, `u128`, rune loops, a called
procedure with a loop and no clauses, and a clause that calls an unsupported
procedure. Writing the contract of `minus` also found the sentinel problem
(`min(i128)` and `max(i128)` are at once the ends of an interval and ordinary
values), which is in `odin-prover_formalisation/FRICTIONS.md`.

### Checked afterwards

`test/wrong` 48 proved / 131 wrong / 100 not proved / 5 not verified, the same
as before the change; `collections/core` 53 proved / 11 trusted in 1.57 s;
`sh playground/type_audit/check.sh /tmp/odin-prover-now` and the five
`playground/mistral/*/check.sh` all pass.

## 27 December — surface bugs, found by porting the whole Why3 gallery

The gallery port (see [GALLERY_PORT.md](GALLERY_PORT.md)) produced a long list of frictions. This is the pass that
closed the ones that are odin-prover's own fault and cheap to fix, in the order they were done. Every fix was checked
against a baseline binary built from the same tree with these edits reverted.

### A pred and a procedure with one name is now refused, not guessed

The worst of them, because it is not a message but a wrong answer: `find_meanings` asks the preds first, so a clause
that says `f(x)` means the logic function and never the procedure's postcondition. In `test/toccata/defunctionalization`
that turned a caller's true `ensures` into `WRONG`; the same ambiguity can also make a clause vacuously true when the pred
happens to agree with the code. Reproduced in nine lines:

```odin
f :: pred(x: int) -> int { 0 }
f :: proc(x: int) -> int { return 1 }              // @Verif ensures result == 1
caller :: proc(x: int) -> int { return f(x) }      // @Verif ensures result == f(x)
```

Before: `WRONG in caller: the return breaks 'ensures result == f(x)'`, with `x = 0, it returns 1` — the clause had been
read as the pred. After: `NOT VERIFIED in caller: 'f' is both a pred and a procedure, so this could mean either; give
one of them another name`. Refusing is deliberate: which of the two was meant is the author's decision, and the two
possible readings differ by a proof.

`test/wrong` had the same clash by accident (`twice` was a pred in `wrong.odin` and a procedure in `foralls.odin`), so
the procedure became `twice_only`. With that, `test/wrong` is 48 proved / 136 wrong / 100 not proved / 5 not verified,
exactly as with the baseline binary.

### `~x` works now

`'~' on this type isn't supported`, in a body and in a clause. In two's complement `~x` **is** `-x-1` for every value a
machine word holds, so it needs no operator of its own:

```odin
case .Xor:
    if value.kind == .Sized && with_bits_only() do return bits_value(...), true
    if value.kind == .Int || value.kind == .Sized { minus_one := Value{... int_const(-1) ...}; return binary(.Sub, minus_one, value) }
```

`ensures result == ~x` and `ensures result == -x - 1` both prove for `int`, and `~x >= 0` proves for a `u8` under
`0 <= x && x < 100`.

### Four messages that pointed at the wrong thing

| before | after |
|---|---|
| `'&' on this type isn't supported`, reported against the **procedure line**, for `&Disk{3, b.rod}` — the reader is sent to a clause with no `&` in it | `'&' on a struct literal can't be verified, because there is no value to point at yet; make it first and take its address, or write new_clone()` |
| `'Marking', because it has the field 't' of a type that can't be in a struct (like a slice)` where `t` is a plain `^Node` | `'Marking' can't be used, because the type of its field 't' can't be in a struct: 'Node' has the field 'kids', which is a slice` |
| `a pred can't be called 'at', because that is something built in`, followed by `there is no label '0' before this` | the first now says `…; give it another name, such as 'element_at'`, and the second explains itself: `there is no label '0' before this: 'at(x, label)' is built in, so a pred of your own called 'at' is never used` |
| `expected an expression. A name for one is 'name := ...' in a line of its own…` for `let x = e in f` | `There is no 'let x = e in f' here: give the value a name with 'x := e' on its own line at the beginning of the pred, and use 'x' after that` |

The struct-field one needs the reason to travel with the record: `Record.unsupported_why` holds `a slice`, `a procedure`,
`an array of structs`, or the chain `'Node' has the field 'kids', which is a slice`, and the two places that report an
unsupported record use it when it is there. `the pred 'X' has no body` also says what a pred looks like now, because one
written without braces is a declaration for an axiom and nothing else.

### The self-verification list was stale, and that hid three proofs

`odin-prover_formalisation/check.sh` expected `power_modulo`, `size_of_type` and `time_for` to be unproved, blocked on u128
and on structs with slice fields. All three **prove** with the current source: u128 is modelled, and a read-only
parameter can expose its scalar fields even when a slice elsewhere in the struct has no representation. The expectations
now ask for 22 proved targets instead of 19 plus 3 blocked.

That is the kind of expectation that rots into a lie, so it was checked for vacuity: a temporary `Probe` contract on
`time_for` (`ensures result == 0`, which is false) is **not** proved. `/tmp/odin-prover-now` was a stale binary — built before
u128 landed — which is why the same command disagreed with a fresh build; the baseline for all the comparisons above was
rebuilt from this tree with these edits reverted, not taken from an old binary.

### Open

- **A binary built outside the repository verifies a different set of files.** `/tmp/odin-prover-baseline`, built from a copy
  of the tree in `/tmp/basecopy`, reports `70 files, 141 procedures` for `./collections/core` where every binary built in
  the repository reports `24 files, 104 procedures` — same command, same repository, different build directory. Whichever
  of the two is right, the difference is invisible in the output and it should not exist.
- The eleven `may keep a reference to the stack memory of a compound literal` warnings are still there (`definitions.odin`
  583/625/626/631/633, `types.odin` 598, `statements.odin` 487, `procedures_in_clauses.odin` 369/371, `calls.odin` 158/159).
  They compile and the proofs are unchanged, but they are the shape of bug that only shows up later.

### The eleven compile warnings were pointing at a real use-after-free

`odin build` printed eleven warnings of one shape: *may keep a reference to the stack memory of … after the procedure
returns*. They are the compiler tracking a pointer that was loaded out of a `^Scope` (the structure the clause evaluator
carries: `theorem: ^Theorem`, `result: ^Value`, `body_type: ^Type`, `outer: ^Scope`) into something that outlives the call.

The trail, in the order it was actually followed:

1. ASAN would have settled it, but `libclang_rt.asan_osx_dynamic.dylib` is not installed for this clang, so
   `-sanitize:address` fails at link time. No sanitizer, no shortcut.
2. Shrinking the shape in a standalone Odin file did not reproduce it: storing a slice, a pointer field, or a map field of
   a struct passed by pointer is not enough, and neither is returning a `^Type` that came from the parameter. The warning
   needs the compiler to be able to *name* the stack object the pointer came from.
3. Stubbing (`return` first) does not help, because the analysis ignores reachability. Deleting does: with
   `evaluate_clause` replaced by a stub, four of the eleven warnings vanished; keeping it but deleting
   `verifier.type_names = scope.theorem.type_names` removed six.
4. That line is the bug. `verifier.type_names = scope.theorem.type_names` assigns a **map**, and Odin copies the header
   while sharing the buckets. `dynamic_map_internal.odin` grows a map by `map_rehash_dynamic` into new storage and then
   `map_free_dynamic` on the old, so after either side grows, the other header reads freed memory: its own inserts vanish
   from it, and when the stale table has no free slot, the insert ends in `panic("unable to insert into a map")`.

That panic is the one in `WHAT_DID_NOT_WORK.md` §12, which had been blamed on concurrency, map capacity and corrupted keys
for weeks. It is none of those, and it is why it could never be reproduced on demand: it needs a theorem whose map grows
while a clause is being evaluated on a borrowed header.

Fixed three ways:

- `borrowed_type_names()` in `definitions.odin` returns a real copy; `evaluate_clause`, `evaluate_after` and the ghost
  invariant path (`ghosts.odin`) use it. A copy of a 0–3 entry map per clause costs nothing measurable:
  `collections/core` 1.70 s before, 1.65 s after, on the same machine and the same `-jobs:2`.
- The four `Scope{theorem = &Theorem{}}` compound literals (`types.odin`, `ghosts.odin`, `definitions.odin` twice) are now
  `new(Theorem)`. Nothing stores `scope.theorem` today, so those were not yet a bug, but one `value.special = scope.theorem`
  later and they would be: the temporary lived exactly as long as the enclosing frame.
- `maps_test.odin` pins Odin's behaviour down: assigning a map shares the buckets, and `borrowed_type_names` returns an
  independent map. If Odin ever changes to copy on assignment, the second test fails and says the copy is no longer needed.

Warning count: 11 before, 5 after. The five that remain are `calls.odin` (2), `procedures_in_clauses.odin` (2) and
`statements.odin` (1), all of the shape `scope.result = &local_value` followed by `evaluate_clause(clause, &scope)`. Those
were checked rather than silenced: `Scope.result` is only ever read (`clauses.odin:301,305,406`) and never stored, and the
`Value` that comes back is a copy whose `type` points at a heap `Type` owned by the `Pred`/`Theorem` in `verifier`. They
are false positives of a conservative analysis, and they are left visible on purpose: the cast that would silence them
(`transmute` or `rawptr`) is exactly what would hide the next real one.

`test/wrong` proves the same 48 targets as before, and the other three counts wobble by one: 136 or 137 wrong, 100 or 99
not proved. The wobble is `ones_wrong`, whose clause is false, so `wrong` is the right verdict and `not proved` is the
search giving up — `-jobs:4` usually finds it, `-jobs:1 -only:ones_wrong` never does. That is a counterexample-search
budget, not a property of the fix, and it should be read as such: a target that reports `not proved` once and `wrong`
another time is telling the truth in neither case about how hard it is.

### `-attempts` printed obligations as if they were verdicts

Reported while reading `test/advent/day01.odin`:

```text
last_floor, 14.8 ms of 15 ms: Unfold_With_Lemmas, 26 stopped, test/advent/day01.odin:13, the return breaks 'ensures result == floor(moves, len(moves))'
```

Nothing was broken: `last_floor` is proved, and four lines further down the same check appears as
`26 proved, …` — the identical line, the identical wording, a different word before the comma. What the line says is:

- `26` is the **number of the check** in `verifier.checks`, not a count of anything (`log(" %d %s", position, answer)`);
- `stopped` is the answer for that check in that attempt: the attempt spent its 15 ms budget before Z3 answered;
- everything after it is `check.what`, the **name of the obligation**, written at the place the check was created
  (`statements.odin:488`, `fmt.tprintf("the return breaks '%s'", clause.text)`). It is phrased as the violation to be
  ruled out, so it is only ever a claim inside `explain.odin`'s `NOT PROVED in …: maybe %s`, and only when no attempt
  proved it.

The line is therefore true but badly written, which is the same failure as the other diagnostics in this file. Fixed:

- the obligation is now introduced with the word `obligation`, so `26 stopped, obligation, test/…:13, the return breaks
  '…'` cannot be read as a verdict;
- `example` became `example so far`, because `HAS_EXAMPLE` is not a counterexample either: it is a model that would be one
  if the axioms and lemmas the attempt was not told about did not rule it out, which is why the search goes on and the
  same check is usually proved (see the comment at `attempts.odin:139`).

Checked: all five acceptance scripts, `test/advent` 9.78 s, and the same day01 line now prints
`26 stopped, obligation, …` next to `26 proved, obligation, …`.

### `-inferred` printed `result` where the code has a variable, and prose where a formula belongs

Reported from `test/advent/day01.odin`:

```text
test/advent/day01.odin:12: found for last_floor: invariant result == floor(moves, i), for what is returned after it
```

The invariant is right and the loop variable is `at`, so the line should have said `at == floor(moves, i)`. Two things were
wrong, and both came from the same shortcut:

- A clause says `result` (the procedure's return value); a loop invariant has to name the variable that is returned, as it
  is at that point (`at`). The guess knew that: `Loop_Candidate.returned` is the variable, and `name_of_returned()` gives
  it. But the *text* of the candidate was the clause text, so `result` was what a reader saw.
- The explanation was glued into the text itself: `add_part` appended `", for what is returned after it"`, and
  `text_to_copy` then looked for that sentence to decide whether to add it again. Because it lives in `text`, it also
  reached `-annotate`, which wrote it into the source as
  `// always true: result == floor(moves, i), for what is returned after it` — a line nobody can copy into a clause.

Fixed by keeping the meaning out of the text:

- `Candidate.returns` holds the variable that the clause's `result` stands for. `text_to_copy` replaces the name when it is
  known, so the line reads `at == floor(moves, i)` and `-annotate` writes the same.
- When `result` really does mean the value the procedure returns at the end (a clause like
  `result == 0 ==> forall n in 1..=i :: floor(moves, n) >= 0`, where a variable would be a different statement), the
  parenthesis `(with 'result' being what the procedure returns at the end)` says so, and a parenthesis cannot be mistaken
  for part of the formula.
- The three places that recognised the old sentence (`explain.odin`, `knowledge.odin`, `log.odin`) now ask
  `candidate.returns != ""`, so the meaning of a candidate is a field and not a substring.

What is still prose, and known: candidates from the shape schemas read `at grows by at most as much as i`. Those are
descriptions of a property rather than formulas, they are not copyable, and they now show up next to copyable ones. Making
them formulas is a separate job.

Checked: `test/advent` 54/54, `test/wrong` unchanged in shape (48 proved), `collections/core` 91 proved / 13 trusted,
self-verification 22 proved, six unit tests, all five acceptance scripts.
