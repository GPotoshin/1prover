# algo63

[algo63](https://toccata.gitlabpages.inria.fr/toccata/gallery/algo63.en.html). Hoare's partition, CACM 4(7), July 1961. The same code is in [hoare](../hoare/FRICTIONS.md), here it is split as in the gallery.

## What was in the way

- **An overflow in `random`**, found by the first run: `rand.int_range(m, n + 1)` stops for `n = max(int)`, and `requires m <= n` allowed that. So the contract was false. It is `m <= n && n < max(int)` now, and where `random` is called that follows from `n < len(a)`.
- Why3 has about 36 clauses for this contract, here there are 6 and no invariant. The pivot is a ghost value there. Here the last clause says that nothing before `i` is greater than something after `j`, which is the same without a pivot. `examples.odin` checks the form of the original too.
- All proofs say "trusting int_range": that a random number lies between its limits is promised in `collections/core/math/rand/rand.1prover`.
