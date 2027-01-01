# algo64

[algo64](https://toccata.gitlabpages.inria.fr/toccata/gallery/algo64.en.html). Hoare's quicksort, CACM 4(7), July 1961.

## What was in the way

- **An overflow in `random`**, found by the first run: `rand.int_range(m, n + 1)` stops for `n = max(int)`, and `requires m <= n` allowed that. So the contract was false. It is `m <= n && n < max(int)` now, and where `random` is called that follows from `n < len(a)`.
- Why3 assumes the contract of `partition`. Here it is the real one from [algo63](../algo63/FRICTIONS.md), so the sort runs.
- The original helps with a predicate and two asserts after the recursive calls. Neither these nor a `decreases` are needed here.
