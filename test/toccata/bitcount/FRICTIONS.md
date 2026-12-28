# What was in the way

Notes from porting [bitcount](https://toccata.gitlabpages.inria.fr/toccata/gallery/bitcount.en.html): the number of bits, the Hamming distance and a parity bit. 8 proved in 1.3 s, without a hint. 48 of 48 planted mistakes are noticed.

- **`intrinsics.count_ones(n)` wasn't known in clauses** if the file doesn't import that package. Its name alone is enough now.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/bitcount -all -no-cache -jobs:1 -budget:20000`

- `count_32` — **not proved** — maybe the return breaks 'ensures result == intrinsics.count_ones(n)'
- `hamming_distance` — **not proved** — it relies on count_32, and that isn't proved
- `with_parity` — **not proved** — it relies on count_32, and that isn't proved

## Search with a 5,000 ms budget on 28 December

The verifier could neither establish `is_triangle` nor exhibit an input
violating the lemma. The lemma needs a separate proof before another
contract can rely on it.
