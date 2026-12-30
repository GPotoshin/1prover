# What was in the way

## Verification on 30 December 2026

7 of 7 declarations proved.

The halving lemma relates the doubled exponent weight to the odd bit removed by the loop.

## Earlier notes from the port

## Recheck on 28 December 2026

All six declarations prove in this run. The loop tracks the exponent with an unbounded ghost value. The `factor_bound` lemma isolates the nonlinear inequality needed before squaring. Integer product inspection no longer enables the real-number solver path. See [the audit](../../STATUS.md) for individual verdicts.

## Earlier observations

Notes from porting [power](https://toccata.gitlabpages.inria.fr/toccata/gallery/power.en.html): x to the n, by squaring: by recursion, with an accumulator, and with a loop. @RESULT@

- **Every type had its own product.** `int` times `int` and `Zahl` times `Zahl` were different functions for Z3, so nothing that was known about one helped with the other. Now there is one.
- **`power(x, n + m)` took 14 s and takes 0.1 s**, because products and induction are tried together at the beginning.
- **It took 8 s or 27 s, by chance.** One proof needed about as long as its limit is. The `assert q <= n` says what was hard in it, that `p * p` doesn't overflow, and now it is 6 s with every seed. Nearly all of that goes into invariants that are guessed and wrong.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./1prover test/toccata/power -all -no-cache -jobs:1 -budget:20000`

- `fast_exp` — **not proved** — maybe the return breaks 'ensures result == power(x, n)'
- `fast_exp_by_loop` — **not proved** — proof search reached the 20000 ms work budget; 'invariant q * e <= n' isn't kept by an iteration; 'invariant r == power(x, n - q * e)' isn't kept by an iteration
- `fast_exp_with` — **not proved** — maybe the call of fast_exp_with breaks its 'requires forall k in 0..=n :: abs(power(x, k) * acc) <= max(int)'
- `of_square` — **not proved** — maybe what it says isn't always true
- `of_sum` — **not proved** — maybe what it says isn't always true
