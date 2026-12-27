# What was in the way

Notes from porting [algo64](https://toccata.gitlabpages.inria.fr/toccata/gallery/algo64.en.html) (Hoare's
quicksort, CACM 4(7), July 1961, pages 321-322), mirror source:
https://github.com/kit-ty-kate/why3/blob/master/examples/algo64.mlw (module Algo64).

**The one real friction: an overflow in `random`.** The first odin-prover run found `random` WRONG with the
counterexample m = 0, n = max(int): the implementation `rand.int_range(m, n + 1)` computes n + 1, which
overflows at n = max(int), and the runtime assertion of `int_range` stops the program. The old contract
`requires m <= n` allowed that input, so the contract was false, not just unproved, and the proofs of
`partition`, `quicksort` and `qs` were blocked with it. The fix is the minimal truthful precondition
`requires m <= n && n < max(int)`; no contract was deleted or weakened elsewhere. At the only call site
(`partition`) the new precondition follows from `n < len(a)`, which odin-prover proves itself. `main()` now also
checks the boundary n = max(int) - 1 at runtime; n = max(int) itself is excluded by the contract.

**What was ported.** The Why3 source takes `partition` as a `val` (an assumed contract, with the pivot as a
ghost ref `x`); for a runtime-correct port the `partition` of algorithm 63 stands in for it, with the same
contract minus the ghost, so this folder is self-contained. On top of it: `quicksort` (partition, then sort
both parts `a[m..j]` and `a[i..n]`) and `qs` (sort the whole slice, doing nothing for an empty one), both
as in the source. The source's `qs_partition` predicate and its two asserts after the recursive calls are
proof helpers for Why3 and are not ported (see below).

**Clauses and LOC.** `algo64.odin` is 179 lines, 70 of them the five procedures with their clause blocks,
the rest runtime checks in `main()`/`check_quicksort()`/`check_qs()`. 11 handwritten clauses, no invariants,
no lemmas, no ghost code: `random` 1 `requires` (`m <= n && n < max(int)`) + 1 `ensures`; `partition`
1 `requires` + 3 `ensures` (as in algo63); `quicksort` 1 `requires` (`0 <= m && m <= n && n < len(a)`, the
source's `0 <= m <= n < length a`) + 2 `ensures` (`is_permutation(old(a), a, m, n + 1)`,
`is_sorted(a, m, n + 1)`); `qs` 2 `ensures` (`is_permutation(old(a), a)`, `is_sorted(a)`). The original
needs about 15 proof annotations plus the assumed `partition` contract.

**Odin result.** `odin check playground/mistral/toccata-next/algo64 -thread-count:2` passes silently.
`odin run playground/mistral/toccata-next/algo64 -thread-count:2` prints `ok`, exit code 0: the boundary
n = max(int) - 1 of `random`, 10 concrete edge cases for `qs` (empty, one element, two elements both ways,
all equal, sorted, reverse sorted, duplicates, negatives), 5 subrange cases for `quicksort` (middle part,
single element m == n, parts touching both ends), 500 random whole-slice sorts cross-checked against
`slice.sort`, and 500 random subrange sorts, each checked against every clause. A planted mutation (dropping
the second recursive call) is caught by the assertions.

**odin-prover result.** Proved, with
`ODIN_PROVER=playground/mistral/odin-prover-f2 sh playground/opus_codex/try.sh playground/mistral/toccata-next/algo64`:
`odin run` prints `ok`, then `random` proved in about 9 ms, `partition` in about 1.3-1.6 s, `quicksort` in
about 0.6-0.7 s and `qs` in about 11 ms, all "trusting int_range". The summary says "4 right and proved,
0 false and not proved, right but not proved: none", and the second run without examples and lemmas says the
same. No invariants were needed, neither for the loops of `partition` nor for the recursion of `quicksort`:
odin-prover finds the loop facts and the decreases (`n - m`) by itself, as it does in `test/toccata/hoare`.

**What was not ported, and why.**
- The `val partition` with its ghost ref `x`: realized by the real partition of algo63 (see above). The
  ghost pivot is not an output here; the region property is stated pivot-free, which says the same (see
  algo63/FRICTIONS.md).
- The `qs_partition` predicate and the two `assert`s after the recursive calls: they only help the Why3
  solvers combine the permutation facts of the two recursive calls; the ported ensures of `quicksort`
  state the end result directly, and odin-prover combines call results itself.
- The `variant { n - m }` of `quicksort`: both recursive calls make `n - m` smaller (j < n and m < i from
  the partition contract), and odin-prover finds the decreases itself, as the odin-prover result above shows.

**Unsupported verifier features.** None remaining. All proofs say "trusting int_range": they use the trusted
clause for `core:math/rand` from `collections/core/math/rand/rand.odin-prover`, which is a trusted assumption by
design, not an unproved obligation of this folder.

- **`examples.odin`**: the runnable check (`main` and the helpers only it needs) lives in `examples.odin`, so `algo64.odin` is the port and its clauses only. `odin run test/toccata/algo64` exits 0 and `odin check` sees nothing but the verified code.
