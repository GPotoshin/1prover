# checking_a_large_routine

[checking_a_large_routine](https://toccata.gitlabpages.inria.fr/toccata/gallery/checking_a_large_routine.en.html). Turing's routine of 1949, which calculates n! with sums only, once with `while` loops and once with `for` loops.

## What was in the way

- 21! doesn't fit in an `int`, so the contract also requires `fact(Zahl(n)) <= max(int)`. Every number on the way is at most that.
- **The version with `for` loops needs no invariant.** The one with `while` loops needs the two of the original: `0 <= r && r <= n && u == fact(r)` and `1 <= s && s <= r + 1 && u == s * fact(r)`. That `v` stays what it was is known, because the inner loop never writes it.
