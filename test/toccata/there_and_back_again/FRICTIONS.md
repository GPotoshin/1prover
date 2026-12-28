# What was in the way

Notes from porting [there_and_back_again](https://toccata.gitlabpages.inria.fr/toccata/gallery/there_and_back_again.en.html). 1 proved (`palindrome`), 2 not proved.

- **No tuples.** Why3 builds `list ('a, 'a)`; here a pair is a small `Pair` struct, and the original's `combine x (reverse y0)` is `pairs x z`, a recursion that walks `x` forward and `z` backward through `last`/`init` and never builds the reversed list — which is exactly the point of the Danvy-Goldberg puzzle.
- **The existential of the original is an explicit argument here.** `ensures exists y0: list 'a. y = y0 ++ ys && ...` needs list append, which odin-prover does not build; it became `ys == drop(y, length(x))` and `result == pairs(x, take(y, length(x)))`. Both say the same thing.
- Convolution does not prove: `convolution_rec  not proved  157.40 s`, ```maybe the return breaks 'ensures result == pairs(x, take(y, length(x)))' / 20000 runs of the code don't break it```. It needs `take`/`drop`/`init`/`last` to be unfolded together, which is the same missing pred-unfolding as in [relabel](../relabel/FRICTIONS.md).
- **The palindrome is a slice, not a list.** `palindrome_rec x y` with two lists of x-twice-the-length became two indices, `lo` and `hi`; the original's `exception Exit` became `return false`. It proves.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/there_and_back_again -all -no-cache -jobs:1 -budget:20000`

- `convolution` — **not proved** — maybe the return breaks 'ensures result == pairs(x, y)'
- `convolution_rec` — **not proved** — maybe the return breaks 'ensures ys == drop(y, length(x))'
