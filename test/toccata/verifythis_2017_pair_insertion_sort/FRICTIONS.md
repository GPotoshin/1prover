# What was in the way

Notes from porting `verifythis_2017_pair_insertion_sort`. Both loops are **not proved**.

- **The shift loops write `a[j + 2] = a[j]`**, so between two iterations the array is not a permutation and the prefix is not sorted; Why3 says this with array updates: `permut_all (old a) a[!j+1 <- !y][!j+2 <- !x]`. odin-prover has `with_element(a, j, v)` for one update but no notation for two, so the invariant that would carry the proof cannot be written.
- **The invariants about the two carried elements** `forall k in 0..<j + 1 :: a[k] <= x` are not true at loop entry (the first round has not shifted anything), odin-prover reports `'invariant forall k in j + 2..<i + 2 :: x <= a[k]' doesn't hold before the loop`; in the original they are kept with the shifted-array form above, so they were dropped here.
- The clauses that remain say what the original says about the result: sorted, and a permutation of what was there.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/verifythis_2017_pair_insertion_sort -all -no-cache -jobs:1 -budget:20000`

- `pair_insertion_sort` — **not proved** — maybe 'invariant is_sorted(a, 0, i)' isn't kept by an iteration; maybe the return breaks 'ensures is_sorted(a)'
