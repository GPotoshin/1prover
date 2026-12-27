# What was in the way

Notes from porting [power](https://toccata.gitlabpages.inria.fr/toccata/gallery/power.en.html): x to the n, by squaring: by recursion, with an accumulator, and with a loop. @RESULT@

- **Every type had its own product.** `int` times `int` and `Zahl` times `Zahl` were different functions for Z3, so nothing that was known about one helped with the other. Now there is one.
- **`power(x, n + m)` took 14 s and takes 0.1 s**, because products and induction are tried together at the beginning.
- **It took 8 s or 27 s, by chance.** One proof needed about as long as its limit is. The `assert q <= n` says what was hard in it, that `p * p` doesn't overflow, and now it is 6 s with every seed. Nearly all of that goes into invariants that are guessed and wrong.
