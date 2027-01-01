# verifythis_2017_maximum_sum_submatrix

[verifythis_2017_maximum_sum_submatrix](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2017_maximum_sum_submatrix.en.html). The rectangle with the largest sum, with Kadane's algorithm over the sums of the columns.

## Still open

- `maximum_submatrix` is not proved: search budget exhausted

## What was in the way

- `rows <= 1000 && cols <= 1000`, because `rows * cols` can overflow and then `len(m) == rows * cols` says nothing.
- The sum of a column over some rows is a pred, and the sum over a rectangle another one. That the two orders of adding give the same isn't found in the outer loop.
