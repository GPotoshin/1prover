# verifythis_2021_shearsort

[verifythis_2021_shearsort](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2021_shearsort.en.html). Sorting an n by n matrix in the order of a snake, one row or column at a time.

## Still open

- `sort_column` is not proved: search budget exhausted
- `sort_all_columns` is not proved: maybe 'invariant forall j in 0..<tid :: column_sorted(m, n, n, j)' isn't kept by an iteration
- `shear_sort` is not proved: maybe the return breaks 'ensures snake_order(m, n)'

## What was in the way

- Insertion sort and the sort of one row are proved: they work directly in the matrix, and everything else stays as it was. `transpose` is proved too. A column is copied out, sorted and copied back, and that it is still a permutation of the whole matrix isn't found.
- `sort_all_columns` needs the contract of `sort_column`, and `shear_sort` needs both. Why this number of rounds is enough is an argument of its own.
