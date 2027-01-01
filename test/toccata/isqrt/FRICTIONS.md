# isqrt

[isqrt](https://toccata.gitlabpages.inria.fr/toccata/gallery/isqrt.en.html). The integer square root, by adding odd numbers and by Newton's method.

## What was in the way

- Newton's loop divides by its estimate, so `z > 0` has to stay true. The invariant `z == (x / y + y) / 2` of the original gives that together with `x < sqr(y + 1)`.
- For the first version `x` is at most 1,000,000,000, so that the squares fit.
