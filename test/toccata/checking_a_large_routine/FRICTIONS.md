# What was in the way

Notes from porting [checking_a_large_routine](https://toccata.gitlabpages.inria.fr/toccata/gallery/checking_a_large_routine.en.html): Turing's routine of 1949 that computes n! with only additions, in two nested loops, once with while loops and once with for loops. Mirror source: https://github.com/kit-ty-kate/why3/blob/master/examples/checking_a_large_routine.mlw

**Result: both routines proved.** `routine` 937.5 ms, `routine2` 980.6 ms, and the same with `-without:examples,lemmas`, so the proofs rest only on the clauses written here. `odin run` and `odin check` pass (dev-2026-12 nightly).

- **What was ported:** both routines, `routine` (while loops) and `routine2` (for loops), with the contract `requires 0 <= n`, `ensures result == fact n`. `fact` is a recursive pred on `Zahl`, so the clauses never overflow; the requires adds `fact(Zahl(n)) <= max(int)`, because the code calculates with `int` and 21! no longer fits. That bound is truthful: every intermediate value is at most fact(n). Plus `main()` with runtime assertions for n = 0..20 against a multiplying `factorial`.
- **Clauses and LOC:** 66 lines of Odin as ported (45 now that the example is in `examples.odin`), 7 handwritten clauses: 1 pred (`fact`), 2 `requires`, 2 `ensures`, 2 `invariant`. No lemma, no ghost.
- **The while-loop version needed its two invariants; the for-loop version needed none.** `routine2` was proved with only `requires`/`ensures`. `routine` was not: odin-prover knew `r <= n` at the outer loop but not what `u` is. The original's own invariants were enough, written as in the original:
  - outer `0 <= r && r <= n && u == fact(r)`
  - inner `1 <= s && s <= r + 1 && u == s * fact(r)`

  The inner one does not mention `v`: odin-prover knows that `v`, which the inner loop never writes, keeps the value `fact(r)` it had before the loop. No `decreases` was needed for either loop.
- **Unsupported or untested features:** none remaining. Recursive preds on `Zahl`, `requires`/`ensures` with `max(int)`, and loop invariants are all used in test/toccata already (fibonacci, power, binomial).

- **`examples.odin`**: the runnable check (`main` and the helpers only it needs) lives in `examples.odin`, so `checking_a_large_routine.odin` is the port and its clauses only. `odin run test/toccata/checking_a_large_routine` exits 0 and `odin check` sees nothing but the verified code.
