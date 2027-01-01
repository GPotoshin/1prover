# Mistakes that were found in 1prover

In their order. What was behind them is in [WHAT_DID_NOT_WORK.md](WHAT_DID_NOT_WORK.md), and nearly each of them has a test.

## 24 December

- Three false proofs: a quantifier in a recursive function of Z3, a lemma about `Zahl` used for an `int`, and a pred with a `Zahl` that was calculated like an `int`.
- After an index outside of its slice, 1prover went on and showed examples for paths that had already stopped.
- A clause that ends in the middle (`ensures x ==`) crashed the parser. 200 clauses cut off at random places became a test.
- An invariant was lost by a millisecond: 59 ms with 60 allowed. What was proved before gets more time.
- Three trusted promises were too strong (`worth` in alpha_beta, the 77 of a binary search, the registers). Nobody checks a trusted clause, so it has to be read like code.

## 25 December

- A fact about `a[m:n]` after a write forgot that the write has to be outside of it. `not (a == b)` was read as "at least two apart". `x << n` in a clause didn't overflow.
- `ensures 1 == 2` was added to each of 465 theorems. None was proved.
- 80 procedures got a random mistake. 77 examples could be run, and all of them did what was said.
- From `core:`: `is_disjoint` was asked for where a procedure only reads, and `append` with a slice of a type parameter crashed.

## 26 December

- `or_else`, `or_return`, `or_break` and `or_continue`. The first version rewrote the code, the second split the state in 40 lines. Comparing them showed three false proofs, two of them old: `test/wrong/control_flow/order.odin`.
- Conversions, typed constants, shifts near the last bit, `min(int) / -1`, `abs(min(int))`. They are in `checks/check_types.sh`.
- `old(x)` in a `requires` made the code for the runs wrong, in two different places.
- 40 false lemmas: 24 `WRONG`, all of them confirmed by Odin, 7 without an example, and 9 proved. Of those, six were about NaN, two about a number that isn't a member of its enum, and one was true after all.

## 27 December

- A sweep over the 259 packages of Odin's `core:`. Crashes went from 60 to 0, runs without an end from 3 to 0, packages with a proof from 8 to 11, and ones without a reason from 20 to 7. A slice in
  a struct was the most common reason for the rest.
- **Enums**: a value is always one of its members. Making one from a number has to be shown, and that is the decision that remained.
- `-json` only writes the document to stdout. `-only` also decides what is reported, and a wrong name is an error. A procedure without parameters says what it returns.
- A parameter that is assigned to made the library for the runs fail, and all examples of the file were lost. What can't be compiled is left out alone now.
- From its own source: `FF_Place` was declared twice, and `make([dynamic]^Type, allocator)` was read as if the allocator were a length.
- From 124 ports: a pred and a procedure with the same name, `~x`, and messages that pointed to the wrong line or named the wrong field. Many of the open proofs needed the same: a recursive pred that is opened once behind a call.

## 28 to 30 December

- Records that link to each other, and what a write to one field leaves as it is. `checks/guards/heap_graphs` has the wrong versions.
- An example is only shown if a run of the real code breaks. `two_sum` had shown one that Odin didn't confirm.
- Advent of Code 2025: 37 of 124 procedures got contracts, 2,619 lines in 13.7 seconds, and two small procedures with products and bits took 86 % of that. Types that weren't supported were the limit, not the proofs.

## 31 December

- Floats: exact clauses, NaN and infinity, rounding errors by the size of a number. `ensures result == x - y` is about the rounded sum again.
- Maps with any key, `or_else` on them, parts and pointers as names for a place, and more from [Odin's overview](https://odin-lang.org/docs/overview/). Each of its 275 examples had been tried, and 43 were
  refused. What still is, is in [TASKS.md](../TASKS.md).
- Two false proofs from the 222 programs: a loop that writes through a pointer from `new`, and one over an array that grows.
- From the review of the syntax: names that are captured, sums that are exact without a word, positions and hashes in contracts, answers of `-ask` that weren't true, and help that named options twice.
- Which procedure reaches which took forever for 2,000 procedures, 2 seconds now.
