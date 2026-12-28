# odin-prover: ergonomics, coverage of idiomatic Odin, and speed

An evaluation from the Advent of Code 2025 suite (`playground/aoc_2025/`), its
twelve runnable repros (`playground/aoc_2025/attempts/`), and about thirty probe
procedures written for this report. It is a measurement of behaviour, not a
soundness audit: it says what the tool did, not what it can never do.

Environment: Apple M1, 8 cores, macOS 15.6.1, idle machine. Binary: the
`./odin-prover` at the repository root, built 28 December 09:44 (commit
`2916b3e`). Every measurement uses `-no-cache` and `-jobs:1` unless the text says
otherwise; times are the prover's own totals unless a row says wall clock, and
one invocation costs about 0.08 s of startup.

The suite is twelve small but real programs: 2,619 lines of solution code, 124
procedures in those files, slices, structs, maps, `[dynamic]` arrays, strings, `i64`/`u64`/`i128`,
recursion, sorting, binary search, union-find, backtracking.

## Scorecard

| Dimension | Rating | In one line |
|---|---|---|
| Ergonomics | 7/10 | the flags and the counterexamples are genuinely good; three leaks cost real time |
| Coverage of idiomatic Odin | 4/10 | scalar-and-slice code is fine; the code people use to *model* a problem is walled off |
| Speed | 6/10 | fast and predictable until nonlinear arithmetic or bit-vectors, then 10–30× slower |

---

## 1. Ergonomics

### 1.1 What the interface gets right

Contracts live in comments next to the code they describe, and `pred`s are
ordinary Odin:

```odin
/* @Verif
repeated_twice :: pred(a: []int) -> bool {
	len(a) > 0 && len(a) % 2 == 0 &&
	forall i in 0..<len(a) / 2 :: a[i] == a[i + len(a) / 2]
}
*/
```

There is no separate specification language, no tactic script, and no project
file. That matters more than it sounds: the whole day 2 solution above was
written and checked inside a single `odin run`-able package.

The failure output is the strongest part of the tool. A refuted contract gives a
file, a line, the clause, and *inputs you can run*:

```
probe.odin:17: WRONG in buggy_lower_bound: the return breaks 'ensures forall i
in result..<len(a) :: a[i] >= value'
      with a = [0], value = 1, it returns 0
```

That was the real output of `-try` on a binary search with a classic off-by-one,
found in **0.85 s** (`attempts/try_finds_bug/`). The same mechanism produces
"20 000 runs of the code don't break it, so it may be right and only need another
clause" when the code is probably fine and the specification is weak — a
distinction most verifiers never bother to make.

`trusted` is honest: a trusted procedure is reported as `trusted without a proof`
and never counted as proved. The auxiliary flags do real work too — `-try`
(run inputs), `-mutate` (find clauses nobody would notice), `-hints` (clauses the
proof does not need), `-assumptions` (requires that are unnecessary), `-stable:N`
(flaky proofs), `-inferred`/`-annotate` (invariants it guessed).

### 1.2 Where the messages hurt

Four of the messages found in this suite are worth fixing on their own:

| Message | Problem |
|---|---|
| `a pred can only have numbers and its own pointers and unions after 'decreases'` | the cause is a `u64` parameter; `decreases` is irrelevant and adding it changes nothing |
| `'Machine', because it has the field 'buttons' of a type that can't be in a struct (like a slice), isn't supported` | names a struct and a field, not the operation; the useful diagnosis (`'Button' … field 'lights'`) appears one level down |
| `the invariant that root isn't less than before the loop isn't true before the loop` | not a sentence |
| `slowest check: 1.4 ms … never: …` after a `WRONG` | a refutation called a "check" reads like something was proved |

All four were reworded: see the appendix.

Against that, three messages are better than most tools manage: the
unannotated-callee error names the callee, the caller and the line; an unknown
predicate gets a suggestion (`'is_sorted_by_lo' isn't known here, did you mean
'is_sorted_down'?`); and the "it is proved if this doesn't overflow" hint is the
right idea even when, as in one case here, the named multiplication
(`rows * cols`, bounded by 100 × 100) cannot overflow.

### 1.3 Three leaks that cost real time

**A green run can hide an unproven goal.** A loop without `decreases` on a
union-find parent walk yields `proved (1 if it terminates)` and **exit code 0**.
Measured exit codes:

| Result | Exit |
|---|---|
| all contracts proved | 0 |
| `trusted` callee | 0 |
| `proved … if it terminates` | **0** (2 since the appendix) |
| `NOT VERIFIED` | 1 |
| `WRONG` | 1 |

A CI gate built on the exit code cannot distinguish "proved" from "proved, and
termination is anybody's guess". *Addressed: see the appendix.*

**`-budget` bounds a search, not a run.** A forty-line procedure with an exact
counting postcondition took **17.4 s under `-budget:5000`** (3.5× the flag) and
22.1 s with the default. With `-annotate` (which also runs the invariant search)
day 3's package went from 0.16 s to 4.0 s. There is no flag that caps the wall
time of a run. *Addressed: `-timeout:<seconds>` in the appendix.*

**`-annotate` output does not feed back.** It writes what it inferred as plain
comments, not clauses:

```odin
// always true: best_i <= i
// always true: i + 1 <= 100
// always true: best_i grows by at most as much as i
```

Eight facts per loop, several trivially true, several linear-rate phrases rather
than formulas — and since they are not `@Verif` clauses, re-running the annotated
directory proves the same thing again. The feature is a useful reading aid, not
the "write the invariants for me" round trip it promises. *Addressed: see the
appendix.*

### 1.4 The workflow rule nobody asks for

Any procedure with a loop and no clauses blocks every caller: *"a loop in a
procedure without clauses isn't supported"*. In this suite that stopped four
solver cores at once (day 2, day 4, day 5, day 6) and the only escape is
`trusted` on the callee. Verifying one function therefore means annotating or
trusting its whole reachable call graph, which is the opposite of incremental
adoption. A `trusted` marker at the call site, or a default contract for
"no effects, no postcondition", would remove most of this friction.

---

## 2. Coverage of idiomatic Odin

### 2.1 The matrix

About twenty constructs probed one at a time, all with contracts, on the same
machine. The probe is `playground/aoc_2025/attempts/coverage_matrix/`.
`proved` means the contract held; `refused` means the prover declined to try.

| Construct | Result | Evidence / message |
|---|---|---|
| `[]int` `[]u8` parameters, `len`, indexing | proved | every package |
| `for i in 0..<n`, `for x in a` | proved | 179 ms for three loops |
| struct field read/write, local and through `^T` | proved | 8 ms / 29 ms |
| local `enum` + `switch` | proved | 2 ms |
| `string` length and byte indexing | proved | 111 ms |
| `map[int]T` insert/lookup/len | proved | 55 ms |
| `u64` arithmetic and bit ops **in code** | proved | 8 ms |
| recursive procedures with recursive `pred` | proved | 32 ms |
| in-place sort with `is_sorted` + `is_permutation` | proved | 3.3 s, no invariants written |
| binary search with `forall` postconditions | proved | ~105 ms |
| `[dynamic]T` | refused except `make([]T, n)` | "anything but make([]T, n) isn't supported" |
| `map` with non-`int` key, or nested in a type | refused | "a map with other keys than int, in a struct, or in anything else isn't supported" |
| `[][]T` | refused | "'[]int' inside of another type isn't supported" |
| reading through an array-of-structs field | refused | "'Box' can't be used … an array of structs" |
| `[]T` where `T` itself holds a slice | refused | "'Button' can't be used … a slice" |
| `u64` (or any non-`int`) in a clause | refused | "a pred can only have numbers …" |
| `&a[i]` on a slice element | refused | "'&' on this type isn't supported" |
| `buf[:]` on a local array, in a statement | refused | "'buf[:]' isn't supported" |
| `buf[:]` as a call argument | proved up to **16 elements** | `[16]int` 22 ms, `[17]int` refused |
| slice copy `b := a` / swap `a, b = b, a` | refused | "a local slice that isn't made by make" |
| stdlib call without clauses (`strings.fields`) | refused | "has no clauses in collections/ or in its package" |
| `i128` product divided by 1000 | not proved (5.8 s) | only a `min(i128) / -1` check is mentioned |

### 2.2 What that costs on a realistic program

Of 124 procedures, 37 carry a contract (30%). The uncovered 70% are not mostly
"too hard mathematics" — they are data modelling:

- **day 7** cannot express its part 2 double-buffered DP (slice swap).
- **day 10** cannot state its search (struct holding a slice).
- **day 11** cannot state its graph (array of structs, plus `[128]` scratch tables
  that cannot be sliced).
- **day 12** cannot state its packing search (structs holding slices of structs
  holding strings).
- **day 2**'s and **day 6**'s parsers cannot be verified because
  `strings.split`/`strings.fields` have no clauses.

Six of the twelve days hit a *type-model* wall before reaching an interesting
proof obligation. That is the single most useful finding of this evaluation: the
front end, not the prover, decides how much of a real Odin program can be talked
about.

### 2.3 What to fix first

1. Arrays of structs as field reads (`h.items[i].value`) — unblocks day 11 and
   most "records of records" code.
2. Slice assignment and swap (`b := a`, `a, b = b, a`) — unblocks every
   double-buffer, DP-over-two-rows and rolling-state loop.
3. `[]T` where `T` holds a slice — unblocks day 10's model type.
4. Non-`int` scalar types in `pred`s (`u64` first) — unblocks every bit-mask
   specification.
5. `[dynamic]T` beyond `make([]T, n)`, and map keys other than `int`.

Items 1–3 alone would have taken this suite from 37 to an estimated 55–60
contracts without any new proof engineering.

---

## 3. Speed

### 3.1 Per package

`-no-cache -all -jobs:1`, sequential, idle machine:

| Package | Contracts | Lines checked | Prover time | s / 1000 lines | Slowest obligation |
|---|---:|---:|---:|---:|---|
| day01 | 8 | 192 | 0.40 s | 2.1 | `count_zeroes` 126 ms |
| day02 | 3 | 251 | 0.15 s | 0.6 | `invalid_repeated_digits` 34 ms |
| day03 | 1 | 134 | 0.16 s | 1.2 | `max_joltage_part1` 121 ms |
| day04 | 4 | 157 | 0.24 s | 1.5 | `neighbor_count` 102 ms |
| day05 | 4 | 149 | 0.13 s | 0.9 | `count_fresh_available` 45 ms |
| day06 | 3 | 220 | 3.76 s | 17.1 | `product_numbers` 3.61 s |
| day07 | 2 | 129 | 0.06 s | 0.5 | `sum_counts` 33 ms |
| day08 | 2 | 183 | 0.18 s | 1.0 | `squared_distance` 140 ms |
| day09 | 4 | 286 | 0.46 s | 1.6 | `largest_part1` 149 ms |
| day10 | 2 | 293 | 7.99 s | 27.3 | `subset_xor` 5.13 s |
| day11 | 2 | 209 | 0.08 s | 0.4 | `route_product` 40 ms |
| day12 | 2 | 416 | 0.07 s | 0.2 | `present_area` 9.9 ms |
| **total** | **37** | **2,619** | **13.7 s** | **5.2** | |

These are the prover's own totals from the `fafnir.txt` next to each package, so
they exclude the ~0.08 s process startup per invocation (twelve invocations add
about a second of wall clock).

Measured ranges over several runs: day06 3.6–4.4 s, day10 8.0–10.6 s. A run taken
while another prover competed for the CPU reported 26 s for day10, so these
numbers assume an otherwise idle machine.

### 3.2 Shape of the distribution

Ten of twelve packages finish in under 0.5 s. Two account for 86% of the total,
and both are *small* procedures:

- `product_numbers` (day 6): six multiplications with a `10^18` bound — nonlinear
  64-bit arithmetic, 3.6 s.
- `subset_xor` (day 10): a bounded loop over `u64` masks with `1 << uint(i)` —
  bit-vector reasoning, 5.1 s.

Excluding those two: **0.92 s per 1000 lines** for 2,106 lines. The README's
"about 1 s per 1000 lines" is then accurate to the digit for this kind of code,
and off by 17–27× for bit-vector or nonlinear obligations — a predictable gap,
but one a user only discovers by hitting it.

### 3.3 Cache, parallelism, startup

| Measurement | Result (wall clock) |
|---|---|
| day01, cache cold vs warm (`-all`) | 0.47 s → **0.07 s** (6.7×) |
| day01, `-no-cache` | 0.50 s |
| whole suite, 12 packages in one invocation, `-jobs:8` | **5.19 s** wall (19.75 s user) |
| whole suite sequentially, `-no-cache` | 13.7 s of prover time, ~14.7 s wall |
| day09 `-jobs:1` vs `-jobs:8` | 0.71 s → 0.31 s (2.3×) |
| floor for a trivial package (2 contracts, 416 lines) | 0.07–0.09 s |

Two things to note. The cache is worth a lot during a edit–check loop, so the
honest number for CI is the `-no-cache` one. And the *reported* "work" time of an
obligation depends on concurrency: `subset_xor` reports 5.1–6.7 s at `-jobs:1` and
20.8 s at `-jobs:8`, even though the suite finishes sooner.

### 3.4 What the extras cost

| Extra | Cost |
|---|---|
| `-annotate` on day03 | 0.16 s → 4.0 s (25×) |
| invariant inference with a missing invariant | minutes; one 50-line case did not finish in 120 s |
| a trivial refutation (`return 0` vs a five-token predicate) | 0.5–0.9 s |
| `-budget:5000` on a multi-obligation procedure | run of 17.4 s |

---

## 4. Reading the three together

Speed and coverage are not independent: the suite is fast because 70% of it is
never checked. What is checked is checked quickly, and the two slow obligations
are slow for a good reason (nonlinear arithmetic, bit-vectors) that has nothing to
do with program size. The ergonomics are better than the coverage deserves — the
tool tells you clearly what it could not do — with the exception of the three
leaks in §1.3, all of which are cheap to close:

1. exit non-zero (or a distinct code) for `proved … if it terminates`;
2. add a `-timeout:<seconds>` for the whole run, not only the solver;
3. make `-annotate` emit clauses it will read back, and drop facts implied by
   other facts.

After that, the type model is where the ceiling is. A verifier that cannot swap
two slices or read a field through an array of structs will keep missing the part
of the program where the interesting invariant lives.

## Reproduce

```sh
# per-package table (sequential, idle machine)
for d in playground/aoc_2025/day*; do
	/usr/bin/time -p ./odin-prover "$d" -no-cache -all -jobs:1
done

# whole suite in one invocation, parallel
/usr/bin/time -p ./odin-prover playground/aoc_2025/day* -no-cache -all -jobs:8

# cache effect
./odin-prover playground/aoc_2025/day01 -all -jobs:1   # cold, then again warm

# the coverage matrix and the -try demo
./odin-prover playground/aoc_2025/attempts/coverage_matrix -no-cache -all -jobs:1
./odin-prover playground/aoc_2025/attempts/try_finds_bug -no-cache -try -jobs:1

# exit codes
./odin-prover playground/aoc_2025/day09 -no-cache -all -jobs:1 -only:lower_bound; echo $?
```

The `-annotate`, `-try` and exit-code observations are also reproducible from
`playground/aoc_2025/attempts/`, whose repros are described in
`playground/aoc_2025/FRICTIONS.md`.

---

## Appendix: what changed since this report

The findings above are left as they were measured. This appendix records what
was changed afterwards, and what was not.

**A green run can no longer hide an unproven goal — exit code 2.** A proof that
only holds "if it terminates" is not the same as a proof, so a run with one of
those and no other failure now exits **2** after saying which kind of claim it
just made:

```
exit 2: one proof is only about the rounds that come to an end, which nothing here shows
```

The rest of the table is unchanged: 0 proved, 1 for `WRONG`/`NOT VERIFIED`, and
now also 130 for an interrupt.

**`-timeout:<seconds>` bounds the run, not a search.** When it fires the run
stops at the next file boundary, prints what it got and exits **124**:

```
-timeout: 14 proved, and this isn't finished: H0, H1, H2, a1 and 1502 more
```

`-budget` is still per-search, so `-budget:5000` can still take 17 s on one
procedure; `-timeout` is the flag that caps the wall time of the invocation.

**`-annotate` writes clauses it reads back.** What the invariant search infers
and what the language can express as a clause now goes out as
`// @Verif invariant …` rather than a plain comment, deduplicated and without
the trivially-true ones. Day 3's package gets seven of them, and re-proving the
annotated directory takes **0.26 s** instead of the 2.21 s the plain comments
cost (4.0 s before that, with `-annotate` running the search again). Facts that
are rates rather than formulas still come out as `// always true:` prose.

**The four messages were reworded:**

| Before | Now |
|---|---|
| `a pred can only have numbers and its own pointers and unions after 'decreases'` | `a pred that calls itself can only count down over int, a pointer or a union of them, and 'v' is u64: what it descends on has to be an int or a Nat` |
| `'Machine', because it has the field 'buttons' of a type that can't be in a struct (like a slice), isn't supported` | `a clause can't use 'Machine', because the type of its field 'buttons' can't be in a struct: a slice of 'Button', which has the field 'lights', which is a slice` |
| `the invariant that root isn't less than before the loop isn't true before the loop` | `the guessed invariant 'n <= len(houses), up to k' is false at the start of the loop` |
| `slowest check: 1.4 ms … never: …` | `slowest check: 1.4 ms … what it had to show: …` |

**The whole-suite stall was a lost token, not a slow theorem.** A run that
printed `737 to prove: algo3, algo5, prime_numbers, algo4, …` and then sat there
had every worker blocked in `take_token` with no timeout, and one scheduler
holding `running = 1` for an attempt that no longer existed: after
`most_promising` picked an attempt, the "assume more" step could drop that same
attempt, and the scheduler started it anyway. Its result never came back, so its
token was never returned, and a run with all tokens stranded cannot finish. The
scheduler now re-checks that the attempt is still there before starting it. The
per-file results are unaffected: the same theorems prove and the same ones fail.

**The progress line stops flickering.** It was redrawn on every scheduler pass,
whether or not it had anything new to say, and the names were reordered every
time an attempt finished. Measured over ten seconds of the same run under a
terminal: 101 redraws, 67 of them word for word the one before, and a name that
had just been proved still sitting at the front. Now the line is written only
when it changes and the names keep the order they were started in — 36 redraws,
none of them repeated, each of them a theorem that actually finished.

**A stopped run now stops its children too.** The scheduler killed only the
process it started with, so the ones that process had started for its attempts
lived on — they were the ones still at 97 % CPU after a `^C` — and they kept the
result pipe open, so the run could not see its last job as finished and waited
forever instead of ending. Each job now leads the processes it starts, and
stopping it stops all of them: `-timeout` ends with its summary and no stray
process, which is what it did before only when no attempt happened to be running.

**Still open.** `-jobs:8` on an 8 GB machine dies inside Odin's own map (`unable
to insert into a map`) instead of saying out of memory; the default of half the
cores is fine. `take_token` still waits without a timeout, so a worker that
loses its token waits forever instead of failing. The loop-without-clauses rule
of §1.4 and the type-model limits of §2.3 are unchanged.

## The suite’s own verdict sheet

[`test/STATUS.md`](../test/STATUS.md) is the sheet: 235 units — the Advent days, the 124 gallery
ports under `test/toccata/`, the formalisation, and `test/wrong` as the negative control — one row
per unit and then every refusal with the prover's own words. `make verdicts` regenerates it;
`python3 test/verdicts.py --from <dump>` rebuilds it without running anything, and exits 0 only
when every refusal is named in its folder's `FRICTIONS.md`.

The run behind the sheet — four units at once, one solver slot each, `-budget:5000 -timeout:240`
— finished all of them: **1,822 declared propositions** (1,842 rows with the 9 inferred lemmas and
11 imported results). 1,273 proved, 36 of those only if they terminate; 6 trusted and 2 supposed;
154 `wrong`, 367 `not proved`, 20 `not verified` — 541 refused, 293 of them outside the negative
control, where 143 refutations are deliberate and every refusal has its line in a folder's notes.

The audit matches by file, line and name, which the handoff's name-indexed dump (1,750 rows) could
not: five of its units were cut short by `-timeout:150`, and same-named procedures in different
files collided. Two limits remain. `-json` writes nothing at all when `-timeout` fires, so a
stopped run looks like no output — a 150 s stop of `test/advent` lost all 54 of its propositions
that way — and a `not verified` row carried no `reason` in the build of 09:44, which the build in
the tree now supplies. Answers also move with the machine: the same flags proved 1,227 and left
413 inconclusive on a box busy with other work, and `fact`'s two obligations came back proved in
7.4 s idle after a loaded sweep had left them open.

What changed since this report was written: the suite grew from twelve Advent days to 235 units,
and §1.3's first two leaks are closed — a conditional proof exits 2, and `-timeout` ends a run.

## Release-build guards and throughput

The installed build adds fatal worker cleanup, cancellation of unused
example processes and consistent counting of displayed axioms after the
suite build. The 30-second interruption check returned exit 124, valid JSON
and all 1,824 rows including the two internal checks. The final build also
passed the three negative modes and the float and reporting guards.

### Throughput

The earlier whole-tree run took 1,143.19 seconds for 27,912 lines, with
224 results from cache. The unit sweep took about 646 seconds wall time
under shared load. Neither reaches the full-suite goal of one second per
1,000 lines. These runs differ in budget, grouping and cache use, so the
difference between them is not a measured optimization.

| Final release, uncached with four slots | Lines | Seconds | Seconds per 1,000 lines | Result |
|---|---:|---:|---:|---|
| Self-verification | 15,288 | 2.89 | 0.2 | 65 proved, 2 trusted |
| Logic gallery | 1,047 | 1.06 | 1.0 | 80 proved |
| Collections | 1,115 | 2.59 | 2.3 | 157 proved, 13 trusted |
| Log-sum-exp | 118 | 2.03 | 17.2 | 7 proved, 3 trusted |

The [architecture decisions](../ARCHITECTURE.md) describe the worker
lifetime, proof conditions, float models, size baseline and remaining work.

Regenerate the sheet with `make verdicts` (`python3 test/verdicts.py --write`);
`python3 test/verdicts.py --from <dump>` rebuilds it without running anything,
and exits 0 only when every refusal is documented. What changed since the
measurement above: the suite grew from twelve Advent days to 235 units; a
conditional proof now exits 2 and `-timeout` ends a run (§1.3); but `-json`
still writes nothing at all when `-timeout` fires, so a stopped run looks like
no output — a 150 s stop of `test/advent` lost all 54 of its propositions that
way — and a `not verified` row carried no `reason` in the build of 09:44, which
the build in the tree now supplies.
