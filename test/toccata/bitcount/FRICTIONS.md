# What was in the way

Notes from porting [bitcount](https://toccata.gitlabpages.inria.fr/toccata/gallery/bitcount.en.html): the number of bits, the Hamming distance and a parity bit. 8 proved in 1.3 s, without a hint. 48 of 48 planted mistakes are noticed.

- **`intrinsics.count_ones(n)` wasn't known in clauses** if the file doesn't import that package. Its name alone is enough now.
