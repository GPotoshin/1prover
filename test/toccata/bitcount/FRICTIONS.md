# bitcount

[bitcount](https://toccata.gitlabpages.inria.fr/toccata/gallery/bitcount.en.html). The number of bits, the Hamming distance and a parity bit. It needs no hint. 48 of 48 planted mistakes are noticed.

## What was in the way

- **`intrinsics.count_ones(n)` wasn't known in clauses** if the file doesn't import that package. Its name alone is enough now.
