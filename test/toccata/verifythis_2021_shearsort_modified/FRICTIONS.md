# What was in the way

## Recheck on 28 December 2026

The insertion sort and row sort now prove. The sorted suffix includes the insertion cursor. Sorting a half-open range directly in the matrix preserves the other entries and the permutation of the whole matrix. The column, transpose, two outer passes and final snake order remain open. See [the audit](../../STATUS.md) for individual verdicts.

## Earlier observations

Notes from porting
[verifythis_2021_shearsort_modified](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2021_shearsort_modified.en.html):
the same shearsort with the fixed number of rounds replaced by "stop when a round changes no column".

- `NOT PROVED in sort_slice` (the same insertion-sort invariant as in `shearsort`), and
  `NOT PROVED in sort_row: maybe the return breaks 'ensures row_sorted(m, n, row, ascending)'`: the copy-out, sort,
  reverse, copy-back of a row, and the `row_sorted` predicate over the flat matrix, which odin-prover will not join.
- `NOT PROVED in sort_column` / `sort_all_columns` / `shear_sort`: the `nochange` flag of the source (a column that had
  to move, a round that changed nothing) needs the two facts the source carries with it — `nochange ==> the column is
  unchanged` and `permut (column m j) (column (old m) j)` — and the whole loop's termination rests on the number of
  inversions of the matrix in snake order, which the source computes with `numof`/`sum` over a function. That measure
  cannot be written as a `decreases` here: the port has no `numof`, and without it the `for cont` loop has nothing that
  falls.
- What would lift it: a numeric measure over a matrix (an inversion count, as Why3's `int.NumOf` and `int.Sum` give), so
  that "a round that changed something lowered the measure" can be stated; and the same `row_sorted` support as
  `shearsort` needs.
- `odin run` on the folder sorts the same 4 by 4 matrix and asserts the same snake order and permutation, so the code is
  the source's algorithm; only the proof is missing.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/verifythis_2021_shearsort_modified -all -no-cache -jobs:1 -budget:20000`

- `shear_sort` — **not proved** — maybe an iteration makes nothing smaller; maybe the return breaks 'ensures snake_order(m, n)'
- `sort_all_columns` — **not proved** — proof search reached the 20000 ms work budget; 'invariant forall j in 0..<tid :: column_sorted(m, n, n, j)' isn't kept by an iteration; 'invariant nochange ==> forall i in 0..<n, j in 0..<n :: m[i * n + j] == old(m[i * n + j])' isn't kept by an iteration
- `sort_all_rows` — **not proved** — maybe 'invariant forall i in 0..<tid :: row_sorted(m, n, i, i % 2 == 0)' isn't kept by an iteration
- `sort_column` — **not proved** — proof search reached the 20000 ms work budget; an index of 'm' is out of bounds; 'invariant forall k in 0..<i, l in 0..<n :: l != col ==> m[k * n + l] == old(m[k * n + l])' isn't kept by an iteration; 'invariant forall k in 0..<i :: m[k * n + col] == a[k]' isn't kept by an iteration
- `sort_row` — **not proved** — proof search reached the 20000 ms work budget; an index of 'm' is out of bounds; 'invariant forall i in 0..<n, k in 0..<j :: i != row ==> m[i * n + k] == old(m[i * n + k])' isn't kept by an iteration
- `sort_slice` — **not proved** — maybe 'invariant forall i1 in 0..<i, k in i1..<i :: a[i1] <= a[k]' isn't kept by an iteration
- `transpose` — **not proved** — proof search reached the 20000 ms work budget; 'invariant forall j in l..<n :: m[k * n + j] == old(m[k * n + j]) && m[j * n + k] == old(m[j * n + k])' doesn't hold before the loop; an index of 'm' is out of bounds
