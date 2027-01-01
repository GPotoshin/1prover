# queens_bv

[queens_bv](https://toccata.gitlabpages.inria.fr/toccata/gallery/queens_bv.en.html). N queens with the free columns and diagonals as bits.

## Still open

- `t` is not proved: maybe 'invariant f >= 0' isn't kept by an iteration
- `queens` is not proved: maybe the return breaks 'ensures result <= 1 << 24'

## What was in the way

- The preds say what the three masks mean, but not that they belong to the array `at`. The original has that as an invariant about ghost fields, and without it nothing can be said about the solutions.
- That there are at most `1 << 24` solutions for the sizes that are allowed is a fact about the numbers of solutions, and no clause gives it.
