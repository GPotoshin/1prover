# What was in the way

Notes from porting [algo63](https://toccata.gitlabpages.inria.fr/toccata/gallery/algo63.en.html) (Hoare's
partition, CACM 4(7), July 1961, pages 321-322), mirror source:
https://github.com/kit-ty-kate/why3/blob/master/examples/algo63.mlw (module Algo63).

**The one real friction: an overflow in `random`.** The first odin-prover run found `random` WRONG with the
counterexample m = 0, n = max(int): the implementation `rand.int_range(m, n + 1)` computes n + 1, which
overflows at n = max(int), and the runtime assertion of `int_range` stops the program. The old contract
`requires m <= n` allowed that input, so the contract was false, not just unproved, and every proof that
relies on `random` was blocked with it. The fix is the minimal truthful precondition
`requires m <= n && n < max(int)`; no contract was deleted or weakened elsewhere. At the only call site
(`partition`) the new precondition follows from `n < len(a)`, which odin-prover proves itself. `main()` now also
checks the boundary n = max(int) - 1 at runtime; n = max(int) itself is excluded by the contract.

**What was ported.** All three declarations of the source. `exchange` swaps a[i] and a[j]; its Why3 ghost
arguments m, n exist only for the `permut_sub` ensures, which follows from the swap itself, so they are left
out and `exchange` carries no clauses — its body is read directly. `random` is the source's
`val random (m n) : int ensures { m <= result <= n }`, a wrapper around `rand.int_range(m, n + 1)` with the
same ensures and the requires the implementation actually needs (see above). `partition` merges the source's
`partition_` and `partition`: Why3 needs the split because the pivot is a ghost ref and i, j are refs, and
its `up_down` is a recursive local procedure; Odin has no ghost refs, so one procedure with named results
`(i, j)` does both, and the recursion is the `for` loop with `break`, which is the same iteration. The final
conditional exchange that puts the pivot into the middle is ported as is.

**Clauses and LOC.** `algo63.odin` is 164 lines, 51 of them the three procedures with their clause blocks,
the rest runtime checks in `main()`/`check_partition()`. 6 handwritten clauses, no invariants, no lemmas, no
ghost code: `random` has 1 `requires` (`m <= n && n < max(int)`) + 1 `ensures`; `partition` has 1 `requires`
+ 3 `ensures` (`m <= j < i <= n`, `is_permutation(old(a), a, m, n + 1)`, and
`forall r in m..<i, s in j + 1..=n :: a[r] <= a[s]`). The Why3 postcondition
`exists x :: (forall r in [m,j] :: a[r] <= x) && (forall r in (j,i) :: a[r] = x) && (forall r in [i,n] :: a[r] >= x)`
is equivalent to the last clause given `m <= j < i <= n` (nothing before i greater than nothing after j
forces the middle to one value and bounds it by the two outer parts), so it is not written as a clause;
`main()` checks it directly at runtime instead. The original needs about 36 proof annotations for the same
contract (requires/ensures/invariants/variants/asserts on exchange, partition_ and up_down).

**Odin result.** `odin check playground/mistral/toccata-next/algo63 -thread-count:2` passes silently.
`odin run playground/mistral/toccata-next/algo63 -thread-count:2` prints `ok`, exit code 0: 1000 random
checks of `random` plus the boundary n = max(int) - 1, the `exchange` cases, 10 concrete edge cases (two
elements, all equal, sorted, reverse sorted, duplicates, negatives, a part in the middle, a part at the end)
and 2000 random partitions, each checked against every clause including the Why3 exists-x postcondition.
Three planted mutations (dropping the final pivot exchange, a strict scan, a wrong break condition) are all
caught by the assertions.

**odin-prover result.** Proved, with
`ODIN_PROVER=playground/mistral/odin-prover-f2 sh playground/opus_codex/try.sh playground/mistral/toccata-next/algo63`:
`odin run` prints `ok`, then `random` proved in about 8 ms and `partition` proved in about 1.2-1.8 s, both
"trusting int_range". The summary says "2 right and proved, 0 false and not proved, right but not proved:
none", and the second run without examples and lemmas says the same. No invariants were needed: odin-prover finds
what the loops of `partition` need by itself, as it does for the same loops in `test/toccata/hoare`.

**What was not ported, and why.**
- The ghost arguments and ghost refs (`ghost m n`, `ghost ghx: ref int`): Odin has no ghost code, and the
  pivot x is an ordinary local here. The contract that needed the ghosts is stated without them.
- The loop invariants, the variant `1 + !j - !i` of `up_down` and the assert after it: odin-prover finds loop
  invariants and decreases itself, and the odin-prover result above shows it manages them for this loop.
- The `assert { !j < !i \/ !j = !i = m \/ !j = !i = n }` of the source is implied by the ported ensures
  `m <= j && j < i && i <= n` and is not written down separately.

**Unsupported verifier features.** None remaining. All proofs say "trusting int_range": they use the trusted
clause for `core:math/rand` from `collections/core/math/rand/rand.odin-prover`, which is a trusted assumption by
design ("what random numbers are is up to the generator"), not an unproved obligation of this folder. The
literal Why3 `exists x` form of the partition postcondition was deliberately not used as a clause (it is
runtime-checked instead); the proved pivot-free form says the same, see above.

- **`examples.odin`**: the runnable check (`main` and the helpers only it needs) lives in `examples.odin`, so `algo63.odin` is the port and its clauses only. `odin run test/toccata/algo63` exits 0 and `odin check` sees nothing but the verified code.
