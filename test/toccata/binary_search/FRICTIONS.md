# What was in the way

Notes from porting [binary_search](https://toccata.gitlabpages.inria.fr/toccata/gallery/binary_search.en.html): six searches in a slice and one in a table. 9 proved in 1.7 s. Four
of the seven need no invariant, the others have one each: the search without branches, the number of steps, and the table.

- **Every binary search needed an invariant** that only says again what the code does: what `low = middle + 1` cuts off was less than `x`. Now that is a guess. It comes from the
  conditions around the assignment, also from `else if`, from `a if c else b`, and for a middle that a procedure chooses.
- **With `i32`** nothing was guessed about the counters, and `forall i in 0..<n` was an error if `n` is an `i32`.
- **The search in a table** was only proved "if it terminates": each round brings only one of its two conditions nearer. Their sum gets smaller, and that is tried now.
- **`at(steps, #loop)`** is what odin-prover prints for the value before the loop, but it isn't something that one can write. `old(steps)` or a label is.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/binary_search -all -no-cache -jobs:1 -budget:20000`

- `search_fast` — **not proved** — maybe 'invariant steps + (1 + log2(high - low) if low < high else 0) <= old(steps) + 1 + log2(len(a))' isn't kept by an iteration
