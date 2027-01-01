# power

[power](https://toccata.gitlabpages.inria.fr/toccata/gallery/power.en.html). x to the n by squaring: with a recursion, with an accumulator and with a loop.

## How it is proved

The halving lemma connects the doubled weight of the exponent with the odd bit that the loop takes out. The exponent is followed with a ghost `Zahl`, and `factor_bound` has the one inequality that isn't linear.

## What was in the way

- **Every type had its own product.** What was known about `int` times `int` didn't help with `Zahl` times `Zahl`. Now there is one product.
- **`power(x, n + m)` took 14 s and takes 0.1 s**, because products and induction are tried together.
