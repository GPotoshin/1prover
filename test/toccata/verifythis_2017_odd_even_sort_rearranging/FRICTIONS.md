# What was in the way

Notes from porting `verifythis_2017_odd_even_sort_rearranging`, the solution that proves termination with the entropy
`sum i * (m - a[i])`. The particular statements are **not proved**.

- **The arithmetic of the lemma needs bounds**: `swap_lowers_entropy` with `(m - a[i])` on both sides is only true when the products fit, and without `m <= 1000000 && j <= 1000` odin-prover reports `WRONG: what it says isn't always true`. With them it is **proved**.
- **`my_swap` cannot keep `entropy(a, m, len(a)) < entropy(old(a), m, len(a))`**, because that is the entropy of the whole array and the lemma is about the two swapped terms: `WRONG ... the return breaks 'ensures entropy(a, m, len(a)) < entropy(old(a), m, len(a))'`. It would need `entropy` to be split at i and j, which is what Why3's `decompose_entropy` does with sequence lemmas on sums.
- **The loop invariants are `not proved`**: `the invariant ok || entropy(a, m, len(a)) < entropy(at(a, L), m, len(a)) isn't kept by an iteration`. They need the same decomposition, and `at(a, L)` gives odin-prover the array but not the sum over it.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/verifythis_2017_odd_even_sort_rearranging -all -no-cache -jobs:1 -budget:20000`

- `odd_even_sort` — **not proved** — maybe 'invariant !ok || is_sorted(a)' isn't kept by an iteration
