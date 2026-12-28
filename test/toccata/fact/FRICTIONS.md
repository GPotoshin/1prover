# What was in the way

[fact](https://toccata.gitlabpages.inria.fr/toccata/gallery/fact.en.html): the two factorial programs of Why3's `examples/fact.mlw`, `FactRecursive` multiplying its way down and the imperative one counting up in `y` while it keeps `r == fact(y)`, with `fact` written as the recursion the library function is defined by and `x <= 20` the port's own bound, because 20! is the largest factorial that fits in Odin's 64-bit `int`.

Both refusals are about that `pred`, and both come down to one step — `fact_rec` returns `x * fact_rec(x - 1)` and promises `result == fact(x)`, and the loop keeps `r == fact(y)` as `y` grows — so each needs `x * fact(x - 1) == fact(x)`. Nothing refutes either one: the prover will not unfold a recursive `pred` by itself, so what the folder needs is that identity as a `lemma` it is allowed to use.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/fact -all -no-cache -jobs:1 -budget:20000`

- `fact_imp` — **not proved** — maybe 'invariant r == fact(y)' isn't kept by an iteration
- `fact_rec` — **not proved** — maybe the return breaks 'ensures result == fact(x)'
