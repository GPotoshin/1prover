# verifythis_2016_matrix_multiplication

[verifythis_2016_matrix_multiplication](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2016_matrix_multiplication.en.html). The product of two matrices with three loops.

## How it is proved

One lemma about numbers puts every element of a finished row before the place that is written. That keeps the invariant about the rows.

## What was in the way

- **The gallery has no program**, only the text of the challenge. Here a matrix is a `[]int` with `m[i * n + j]`.
- `n <= 24` keeps the sums in an `int`, and `c` has to begin with zeros, like a new array of the original. Without that 1prover showed a `c` with a 1 in it.
