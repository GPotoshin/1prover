# What odin-prover cannot do yet: the AoC 2025 suite as a stress test

The twelve packages `day01/` … `day12/` are real Odin programs: slices, structs,
maps, `[dynamic]` arrays, strings, `i64`/`u64`/`i128`, recursion, union-find,
binary search, backtracking. Each one is small enough to read and big enough to
run into a different corner of the verifier. The verified part stays green (see
`report.md`); this file records what broke while trying to extend the contracts
from the arithmetic helpers into the actual solver cores.

Every item below has a runnable repro in `attempts/<name>/`:

```sh
./odin-prover playground/aoc_2025/attempts/<name> -no-cache -all -jobs:1 -budget:5000
```

`-budget:5000` keeps finding 8 short; it changes no verdict below.

The observations are from the `./odin-prover` binary at the repository root
(28 December build, commit `2916b3e`).

## Summary

| # | Limit | Severity | Repro |
|---|---|---|---|
| 1 | a callee with a loop and no clauses blocks its caller | high | `attempts/unannotated_callee` |
| 2 | a slice cannot be copied or swapped between variables | high | `attempts/slice_alias` |
| 3 | `buf[:]` on a local fixed array: statement form refused, argument form capped at 16 elements | high | `attempts/array_slice` |
| 4 | reading through an array-of-structs field is refused, blamed on the type | high | `attempts/array_of_structs` |
| 5 | `[]T` cannot be a parameter type when `T` holds a slice | high | `attempts/nested_slice_param` |
| 6 | a `pred` over `u64` parses but cannot be used in a clause | high | `attempts/u64_pred` |
| 7 | a missing cross-loop invariant is reported as a failed input search | medium | `attempts/generator_limit` |
| 8 | `-budget` bounds one search, not the run | medium | `attempts/budget_inference` |
| 9 | refutations are slow, and two diagnostics are garbled | low | `attempts/wrong_diagnosis` |

## 1. A callee with a loop and no clauses blocks its caller

```
attempts/unannotated_callee/probe.odin:15: NOT VERIFIED in sum_loop: a loop in
a procedure without clauses isn't supported
  counted_without_clauses calls 'sum_loop' on line 22, which has no clauses, so
  it is executed there
```

There is no per-call "assume this" and no default contract, so verifying one
procedure means annotating (or trusting) everything it reaches, transitively.
For the AoC suite that stopped day 2 (`decimal_digits`), day 4
(`remove_accessible_wave`), day 5 (`sort_ranges`) and day 6 (`find_operation`)
in exactly the same way: four solver cores are one unannotated helper away from
being checkable.

The message itself is one of the better ones: it names the line, the callee and
the call site. The workaround works too:

```
  sum_loop            trusted                  without a proof
  counted_with_trust  proved           7.8 ms  trusting sum_loop
```

so `trusted` is a usable escape hatch — it just has to be written on the callee,
not at the call site.

## 2. A slice cannot be copied or swapped between variables

```
attempts/slice_alias/probe.odin:13: NOT VERIFIED in copy_slice: a local slice
that isn't made by make isn't supported
attempts/slice_alias/probe.odin:21: NOT VERIFIED in swap_slices: assigning to a
parameter isn't supported
```

`b := a` and `a, b = b, a` are the two ways Odin swaps buffers. Day 7 part 2 is
a row-by-row DP with exactly this double buffer:

```odin
active, next_active = next_active, active
ways, next_ways = next_ways, ways
```

so the whole day 7 part 2 solver is unverifiable, and no rewrite helps: assigning
`swap := active; active = next_active; next_active = swap` fails at the first
statement with "a local slice that isn't made by make isn't supported". Two
different messages describe one limitation.

## 3. `buf[:]` on a local fixed array

```
attempts/array_slice/probe.odin:20: NOT VERIFIED in statement_slice: 'buf[:]'
isn't supported
attempts/array_slice/probe.odin:35: NOT VERIFIED in argument_slice_large: a
slice of a large fixed array isn't supported
```

The same file proves `use(buf[:], i)` for `buf: [8]int` and fails for
`buf: [17]int`, so the argument form works up to **16 elements**. Measured
boundary: `[16]int` proved in 22 ms, `[17]int` refused. The statement form
(`s := buf[:]`) is refused at every size, with a different message.

Day 11 keeps three `[MAX_DEVICES]` scratch tables and passes `memo[:]`,
`seen[:]`, `visiting[:]`; at 128 entries each that is both problems at once.
The cap of 16 is not documented in `-help` or in the README.

## 4. Arrays of structs cannot be read through

```
attempts/array_of_structs/probe.odin:26: NOT VERIFIED in read_through_array:
'Holder' can't be used, because the type of its field 'items' can't be in a
struct: an array of structs
  read_scalar         proved           2.3 ms
  read_through_array  not verified
```

`read_scalar` reads `h.other` and proves; `read_through_array` reads
`h.items[0].value` and the *type* is declared unusable. The message blames the
field type rather than the operation, which sends the reader looking for a type
change that is not the fix.

This is day 11's `Graph { devices: [MAX_DEVICES]Device }`: the graph model cannot
appear in any clause, so `count_paths` — the day's only interesting algorithm —
cannot be specified.

## 5. `[]T` where `T` holds a slice

```
attempts/nested_slice_param/probe.odin:22: NOT VERIFIED in count_buttons:
'Button' can't be used, because the type of its field 'lights' can't be in a
struct: a slice
  count_buttons_in_struct  proved           2.9 ms
```

Note the asymmetry: the same `Button` is fine as `Machine.buttons` (only its
length is read), and refuses as soon as `[]Button` becomes a parameter. The
caller's diagnostic then cascades:

```
solution.odin:222: NOT VERIFIED in min_joltage_presses: 'Machine', because it
has the field 'buttons' of a type that can't be in a struct (like a slice),
isn't supported
```

which names the outer struct, the outer field, and no cause. Day 10's `Button`
holds `lights: []int`, so the day's part 2 search cannot be specified at all.

## 6. `pred` over `u64`

```
attempts/u64_pred/probe.odin:15: NOT VERIFIED in u64_bits: a pred can only have
numbers and its own pointers and unions after 'decreases'
  in the pred 'bits_u64'
  in 'ensures result == int(bits_u64(value))'
```

The pred parses; using it fails, and the message is about `decreases`, which has
nothing to do with it (adding `decreases v` changes nothing). The `Nat` version
of the same pred works, so the restriction is the parameter type, not the
recursion. Since every bit mask in days 10 and 12 is a `u64`, this rules out
specifications about parity, bit counting and subset XOR.

## 7. A missing cross-loop invariant is reported as a failed input search

```
attempts/generator_limit/probe.odin:36: STOPPED in greedy, without a proof so
far: an index of 'a' is out of bounds
  isolated  proved          11.2 ms
  greedy    not proved       5.01 s
```

`isolated` carries the same precondition (`12 <= len(a)`, digits `1..9`) and
proves at once, so the precondition is not the problem: what the prover cannot
build is a *state after some loop iterations* that violates the invariant. The
user sees "an index of 'a' is out of bounds" and no counterexample. With my own
invariants added to the day 3 package the reports shrink to 2.8 s, and one of
them names the shape of the missing fact:

```
solution.odin:94: NOT PROVED in max_joltage_part2: maybe 'invariant best <= last'
doesn't hold before the loop
     94 | for i in start..<last + 1 {
  it couldn't be tried: none of 308149 inputs satisfies the requires
```

The invariant that is actually missing (`start + 12 - offset <= len(a)`) belongs
to the *outer* loop while the failure is reported on the inner one. Without
annotations the invariant search offered `best <= i` and three linear-rate
guesses, and none of them rules out `best == len(a)`, which is the obligation the
proof needs. In the day 3 package that is the difference between 20.5 s of
guessing and 2.8 s with the invariants written.

## 8. `-budget` bounds one search, not the run

```
./odin-prover playground/aoc_2025/attempts/budget_inference -no-cache -all \
    -jobs:1 -budget:5000
-> count_accessible_exact  not proved      17.42 s
   22.65 s of work on 1 processes at once
```

A 40-line procedure with a 5 s budget spends 17.4 s in that procedure: the
budget is per solver search and the procedure has several, so the wall time can
be a multiple of the flag. Without `-budget` the same file takes 22.1 s. The
same contract written on the real day 4 file and run without `-budget` did not
finish in 120 s before I killed it.

For a tool whose README advertises "1 s per 1000 lines" this matters: an agent
running a batch of packages needs an upper bound on the *run*.

## 9. Slow refutations and two garbled diagnostics

```
attempts/wrong_diagnosis/probe.odin:17: WRONG ... 507.3 ms   (return 0 vs a Nat recursion)
attempts/wrong_diagnosis/probe.odin:23: WRONG ... 561.5 ms   (bounds, missing x precondition)
slowest check: 1.4 ms ... never: the invariant that root isn't less than before
the loop isn't true before the loop
```

The refutations are correct and give their inputs, but half a second for
`return 0` against a five-token predicate is slow, and the `slowest check` line
is not a sentence. The same summary line calls a `WRONG` result a "check", which
reads as if something had been proved.

A related case from the real packages: `popcount_u64` (`v &= v - 1`) gets
`NOT PROVED` after 2 s with the guess `v isn't greater than before the loop`,
which is true and useless; the needed shape `result + bits(v) == bits(value)`
cannot even be written because of finding 6.

## What the suite shows working

Not everything here is a failure; these carry real weight in the solutions:

- **Binary search with full quantifier specs.** `lower_bound` and `upper_bound`
  in `day09` prove in ~105 ms each, with
  `forall i in 0..<result :: a[i] < value` and its mirror image.
- **Union-find `find_root`**, including termination: 16 ms, with
  `requires forall k :: parent[k] <= k` and `decreases root`.
- **An existential witness.** `day02` proves
  `repeated_twice(a) ==> invalid_repeated(a)` (part 1 IDs are a subset of part 2
  IDs) in 63 ms, witness `k = len(a) / 2` — the kind of step the day's
  otherwise-unprovable aggregate needed.
- **Aggregate loops with recursive predicates.** `day01` proves both counters
  against `landings_after`/`zeroes_after` in ~120 ms each.
- **`trusted` marks and honest reporting.** A trusted callee shows up as
  `trusted without a proof`, never as `proved`.

## Reproducing the whole picture

```sh
# the green part: all 12 packages, tests plus both prover modes
playground/aoc_2025/check_all.sh

# the findings, one directory each (coverage_matrix and try_finds_bug are the
# demos used in ../ODIN_PROVER_EVALUATION.md, not frictions)
for d in playground/aoc_2025/attempts/*/; do
	./odin-prover "$d" -no-cache -all -jobs:1 -budget:5000
done
```
