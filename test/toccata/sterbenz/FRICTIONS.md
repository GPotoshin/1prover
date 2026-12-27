# What was in the way

Notes from porting [sterbenz](https://toccata.gitlabpages.inria.fr/toccata/gallery/Sterbenz.en.html): the difference of two floats that are close enough has no rounding error. @RESULT@

- **It wasn't provable at all**, because Z3 is too slow for that question about bits. It is a general fact about sums of floats in odin-prover now, and holds in every program without a hint. The original goes through Coq. Here the theorem is trusted, as the rest of what odin-prover knows about rounding.
