# What was in the way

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
