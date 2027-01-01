# isqrt_von_neumann

[isqrt_von_neumann](https://toccata.gitlabpages.inria.fr/toccata/gallery/isqrt_von_neumann.en.html). The root bit by bit, for a `u32`.

## How it is proved

Every `u32` is allowed. The trial and the rest are calculated in wider numbers. One lemma follows the square of the trial bit through the shifts, the other one gives both limits after either branch.

## What was in the way

- Why3 proves it in the arithmetic of bit vectors. Here the invariants are about `Zahl`, so each step has to show that `res | bits` is `res + bits`.
