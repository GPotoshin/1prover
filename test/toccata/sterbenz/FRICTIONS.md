# sterbenz

[sterbenz](https://toccata.gitlabpages.inria.fr/toccata/gallery/Sterbenz.en.html). The difference of two floats that are close enough has no rounding error.

## What was in the way

- **It wasn't provable at all**, because Z3 is too slow for that question about bits. It is a general fact about sums of floats in 1prover now, and holds in every program without a hint. The original goes through Coq. Here the theorem is trusted, as the rest of what 1prover knows about rounding.
