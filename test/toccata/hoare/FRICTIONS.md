# What was in the way

Notes from porting Hoare's algorithms 63 (partition), 64 (quicksort) and 65 (find). In the end there are 10 clauses for all three, and no
invariant, assert or `decreases` at all. Why3 has 36 + 15 + 18 (`requires`, `ensures`, `invariant`, `variant`, `assert`, `writes`), because its
`partition` also needs ghost results and the proofs of quicksort and find are helped with asserts about the permutation.

`quicksort` and `find` were proved at the first try. All of the changes were for `partition`, or for things that aren't about proving.

## Solved in odin-prover

1. **A folder in `collections/` without clauses counted as broken**, so `import "core:math/rand"` didn't work before there was a file for it.
2. **Default and named parameters** weren't understood, and `rand.int_range(m, n + 1)` has one. Not yet for a group with left-out arguments.
3. **`result` wasn't known if Odin names it** with `-> (i, j: int)`.
4. **Three new guesses for loops**: what a scan like `for a[i] <= x do i += 1` has passed, that `x` is still `a[f]`, and what is true at the end of
   `for { ... if i >= j do break ... }`. With these the loops of `partition` need no invariant.
5. **`decreases` for procedures that call each other or themselves on a part**: `n - m` is found.
6. **`odin-prover` crashed when Z3 was interrupted** while an attempt was just ending. The two threads now agree on who is last.
7. **A lost attempt was silent.** If an attempt crashes, or Z3 doesn't accept a formula, there is a NOTE now.

## Still there

- Two parts of the same slice that overlap as two arguments need `requires is_disjoint(...)`. That's why these procedures get `a, m, n` as in 1961 and not `a[m:n+1]`.
- Of 24 changes that should break something, 21 are refused. The other three are harmless: one scans an element twice, and two never end, which
  the result says with "if it terminates".
