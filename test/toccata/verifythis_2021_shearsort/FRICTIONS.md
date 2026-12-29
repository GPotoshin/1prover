# What was in the way

## Recheck on 28 December 2026

The insertion sort and row sort now prove. The sorted suffix includes the insertion cursor. Sorting a half-open range directly in the matrix preserves the other entries and the permutation of the whole matrix. The column, transpose, two outer passes and final snake order remain open. See [the audit](../../STATUS.md) for individual verdicts.

## Earlier observations

Notes from porting [verifythis_2021_shearsort](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2021_shearsort.en.html):
snake-order sort of an n by n matrix, the sequential form of the Why3 parallel development.

- `NOT PROVED in sort_slice: maybe 'invariant forall i1 in 0..<i, k in i1..<i :: a[i1] <= a[k]' isn't kept by an
  iteration`, with `40000 runs of the code don't break it`. The insertion sort is the `val sort` that Why3 leaves
  abstract, so the source never proves it; the invariants here are the three that make the swap keep the sorted prefix,
  and odin-prover does not carry them past the `a[j], a[j-1] = a[j-1], a[j]` swap.
- `NOT PROVED in sort_row: maybe the return breaks 'ensures row_sorted(m, n, row, ascending)'` and
  `... maybe 'invariant forall i in 0..<n, k in 0..<j :: i != row ==> m[i * n + k] == old(m[i * n + k])' isn't kept by an
  iteration` (638 s for that procedure alone): the row is copied into a slice, sorted there, reversed for a descending
  row, and copied back, exactly as the source does it, and the two copy loops are what odin-prover cannot join up with the
  `row_sorted` predicate over the flat matrix.
- `NOT PROVED in sort_column: maybe 'invariant forall k in 0..<i, l in 0..<n :: l != col ==> m[k * n + l] ==
  old(m[k * n + l])' isn't kept by an iteration` (316 s), and the same shape for `transpose`, `sort_all_rows`,
  `sort_all_columns` and `shear_sort`: all seven procedures of the file end `not proved`, none `not verified`, so every
  clause parses and is modelled; none of them is discharged.
- What would lift it: `is_sorted`-style facts that survive a copy between a slice and a row of a flat matrix, and a
  `row_sorted`/`column_sorted` predicate that the prover can instantiate per index instead of unfolding the whole
  `forall j, k` pair. Why3 gets this from `permut` and `sorted` as library predicates over `array`.
- `odin run` on the folder shearsorts a 4 by 4 matrix into the snake order `1 2 3 4 / 8 7 6 5 / 9 10 11 12 / 16 15 14 13`
  and checks every clause of `snake_order` plus `transpose` twice being the identity.
