# What was in the way

Notes from porting `verifythis_2017_maximum_sum_submatrix`: Kadane over the column sums of every pair of rows. Kadane
itself is **proved**; the outer loop is **not proved**.

- **The maximality clause is false under overflow.** With `forall l in 0..=len(a), h in l..=len(a) :: result >= array_sum(a, l, h)`, odin-prover says `WRONG in maximum_subarray: the return breaks 'ensures forall l in ...'`, then `with a = [1, 9223372036854775807], it returns 1` and `'cur += a[i]' on line 52 overflows there`. It needs the sums to fit, which the original assumes; the clause is left out and the total is only what `array_sum` says.
- **`len(m) == rows * cols` is not a bound on its own**: `it stops here, Bounds check failed: 0 is out of range 0..<0` with `rows = 4611686018427387904`, `'rows * cols'` overflowing. It needs `rows <= 1000 && cols <= 1000`, which is now in the requires.
- **The four-quantifier invariants of the original cost minutes**, so the invariants about `matrix_sum` over every (rl, rh, cl, ch) are reduced to the ones about the column sums.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

The earlier run timed out at 150 seconds. The incomplete output identified this unresolved check.

- `maximum_submatrix` — **interrupted** — maybe 'invariant s == matrix_sum(m, cols, rlo, rhi, clo, chi)' isn't kept by an iteration
