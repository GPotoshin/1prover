# verifythis_2021_shearsort_modified

[verifythis_2021_shearsort_modified](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2021_shearsort_modified.en.html). The same, but it stops when a round changes no column.

## Still open

- `sort_column` is not proved: search budget exhausted
- `sort_all_columns` is not proved: search budget exhausted
- `shear_sort` is not proved: maybe an iteration makes nothing smaller

## What was in the way

- Insertion sort and the sort of one row are proved: they work directly in the matrix, and everything else stays as it was. `transpose` is proved too. A column is copied out, sorted and copied back, and that it is still a permutation of the whole matrix isn't found.
- `sort_all_columns` needs the contract of `sort_column`, and also has to show that `nochange` is true only if nothing has changed.
