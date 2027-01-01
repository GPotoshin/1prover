# algo65

[algo65](https://toccata.gitlabpages.inria.fr/toccata/gallery/algo65.en.html). Hoare's find in the corrected version, CACM 4(7), July 1961. After `find(a, m, n, k)` the element at `k` is the one that would be there if that part was sorted.

## What was in the way

- **An overflow in `random`**, found by the first run: `rand.int_range(m, n + 1)` stops for `n = max(int)`, and `requires m <= n` allowed that. So the contract was false. It is `m <= n && n < max(int)` now, and where `random` is called that follows from `n < len(a)`.
- Why3 assumes the contract of `partition`. Here it is the real one from [algo63](../algo63/FRICTIONS.md).
- The three asserts of the original after the recursive calls aren't needed, and neither is a `decreases`.
