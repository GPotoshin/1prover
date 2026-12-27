# What was in the way

Notes from porting [algo65](https://toccata.gitlabpages.inria.fr/toccata/gallery/algo65.en.html) (Hoare's
find, fixed version, CACM 4(7), July 1961, pages 321-322), mirror source:
https://github.com/kit-ty-kate/why3/blob/master/examples/algo65.mlw (module Algo65).

**The one real friction: an overflow in `random`.** The first odin-prover run found `random` WRONG with the
counterexample m = 0, n = max(int): the implementation `rand.int_range(m, n + 1)` computes n + 1, which
overflows at n = max(int), and the runtime assertion of `int_range` stops the program. The old contract
`requires m <= n` allowed that input, so the contract was false, not just unproved, and the proofs of
`partition` and `find` were blocked with it. The fix is the minimal truthful precondition
`requires m <= n && n < max(int)`; no contract was deleted or weakened elsewhere. At the only call site
(`partition`) the new precondition follows from `n < len(a)`, which odin-prover proves itself. `main()` now also
checks the boundary n = max(int) - 1 at runtime; n = max(int) itself is excluded by the contract.

**What was ported.** The Why3 source takes `partition` as a `val` (an assumed contract, with the pivot as a
ghost ref `x`); for a runtime-correct port the `partition` of algorithm 63 stands in for it, with the same
contract minus the ghost, so this folder is self-contained. On top of it: `find` — partition, then continue
in the one part that contains k (`if k <= j` recurse into `a[m..j]`, `if i <= k` into `a[i..n]`; at most one
of the two runs, since j < i). After `find(a, m, n, k)`, a[k] holds the element that would stand at k if
a[m..n] was sorted. The source's three asserts after the recursive calls are proof helpers for Why3 and are
not ported (see below).

**Clauses and LOC.** `algo65.odin` is 156 lines, 63 of them the four procedures with their clause blocks,
the rest runtime checks in `main()`/`check_find()`. 10 handwritten clauses, no invariants, no lemmas, no
ghost code: `random` 1 `requires` (`m <= n && n < max(int)`) + 1 `ensures`; `partition` 1 `requires` +
3 `ensures` (as in algo63); `find` 1 `requires` (`0 <= m && m <= k && k <= n && n < len(a)`, the source's
`0 <= m <= k <= n < length a`) + 3 `ensures` (`is_permutation(old(a), a, m, n + 1)`,
`forall r in m..=k :: a[r] <= a[k]`, `forall r in k..=n :: a[k] <= a[r]`). The original needs about 18 proof
annotations plus the assumed `partition` contract.

**Odin result.** `odin check playground/mistral/toccata-next/algo65 -thread-count:2` passes silently.
`odin run playground/mistral/toccata-next/algo65 -thread-count:2` prints `ok`, exit code 0: the boundary
n = max(int) - 1 of `random`, 12 concrete edge cases (one element with m == n == k, k == m, k == n, all
equal, sorted, reverse sorted, duplicates, negatives, a part in the middle) and 300 random arrays with every
k of a random part, each checked against every clause and against the intent: a[k] equals what `slice.sort`
puts at position k of the part. A planted mutation (`k <= j` changed to `k < j`) is caught by the assertions.

**odin-prover result.** Proved, with
`ODIN_PROVER=playground/mistral/odin-prover-f2 sh playground/opus_codex/try.sh playground/mistral/toccata-next/algo65`:
`odin run` prints `ok`, then `random` proved in about 9 ms, `partition` in about 1.3 s and `find` in about
0.35 s, all "trusting int_range". The summary says "3 right and proved, 0 false and not proved, right but not
proved: none", and the second run without examples and lemmas says the same. No invariants were needed,
neither for the loops of `partition` nor for the recursion of `find`: odin-prover finds the loop facts and the
decreases (`n - m`) by itself, as it does in `test/toccata/hoare`.

**What was not ported, and why.**
- The `val partition` with its ghost ref `x`: realized by the real partition of algo63 (see above). The
  ghost pivot is not an output here; the region property is stated pivot-free, which says the same (see
  algo63/FRICTIONS.md).
- The three `assert`s after the recursive calls (about `permut_sub` and about what the untouched part
  still holds): they only help the Why3 solvers; the ported ensures of `find` state the end result
  directly, and odin-prover combines call results itself.
- The `variant { n - m }` of `find`: both recursive calls make `n - m` smaller (j < n and m < i from the
  partition contract), and odin-prover finds the decreases itself, as the odin-prover result above shows.

**Unsupported verifier features.** None remaining. All proofs say "trusting int_range": they use the trusted
clause for `core:math/rand` from `collections/core/math/rand/rand.odin-prover`, which is a trusted assumption by
design, not an unproved obligation of this folder.

- **`examples.odin`**: the runnable check (`main` and the helpers only it needs) lives in `examples.odin`, so `algo65.odin` is the port and its clauses only. `odin run test/toccata/algo65` exits 0 and `odin check` sees nothing but the verified code.
