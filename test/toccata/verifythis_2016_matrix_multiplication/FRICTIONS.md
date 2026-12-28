# What was in the way

Notes from porting [verifythis_2016_matrix_multiplication](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2016_matrix_multiplication.en.html). 1 not proved, none wrong.

- **The gallery page has no Why3 program**, only the challenge text and the Java/C pseudocode, so this is that pseudocode translated: a flat `[]int` per matrix, `m[i * n + j]`, and the three loops in the original order.
- **A matrix is two indices, and odin-prover has one.** `dot(a, b, n, i, j, k)` is the innermost `k` loop as a recursion, so the clause `c[i * n + j] == product(a, b, n, i, j)` says the whole product; `product  not proved` with ```maybe 'invariant forall q in 0..<n :: c[i * n + q] == dot(a, b, n, i, q, k)' doesn't hold before the loop``` and ```maybe 'invariant forall r in 0..<i :: forall q in 0..<n :: c[r * n + q] == product(a, b, n, r, q)' isn't kept by an iteration```. Nested quantifiers over index arithmetic are what it has no schema for; the three invariants are stated, not proved.
- **Why3's `int` is unbounded, Odin's is 64 bits**, so the port needs `n <= 24` and `forall q in 0..<n * n :: c[q] == 0` (the pseudocode's `new int[n][n]`) as requires. Without the zero one odin-prover answers `WRONG ... with a = [1], b = [1], c = [1], n = 1`, correctly.
- Both slices are written, so `is_disjoint(a, c) && is_disjoint(b, c)` is needed, as in [dancing_links](../verifythis_2015_dancing_links/FRICTIONS.md).

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/verifythis_2016_matrix_multiplication -all -no-cache -jobs:1 -budget:20000`

- `matrix_multiply` — **not proved** — maybe 'invariant forall q in 0..<n :: c[i * n + q] == dot(a, b, n, i, q, k)' doesn't hold before the loop
