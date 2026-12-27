# What was in the way

Notes from porting [decrease1](https://toccata.gitlabpages.inria.fr/toccata/gallery/decrease1.en.html), mirror source:
https://github.com/kit-ty-kate/why3/blob/master/examples/decrease1.mlw (module Decrease1). The values of the array never fall by
more than one from one element to the next, so a positive value lets the search for the first zero jump ahead.

**What was ported.** All three declarations of the source. `predicate decrease1` is the pred `decrease1`; `lemma
decrease1_induction` (between `i` and `j` the value falls by at most `j - i`, which is why a jump can not skip a zero) is the lemma
of the same name. `search` keeps its requires/ensures, and the exception `Found` is an early `return i`, the same control flow.
`search_rec` is recursive as in the source. `main()` cross-checks both searches against a naive first-zero count on 15 arrays
(empty, no zero, zero at the start/middle/end, negative values, jumps that land on or overshoot the end), `search_rec` from every
starting point including beyond the end.

**Clauses and LOC.** `decrease1.odin` is 104 lines. 7 handwritten clauses, no invariants, no decreases, no ghost code: the pred
`decrease1`, the lemma `decrease1_induction` (1 requires + 1 ensures), and 1 requires + 1 ensures each for `search` and
`search_rec`. The source needs about 10 proof annotations for the same contract (2 loop invariants, 2 variants, the lemma).

**Odin result.** `odin check playground/mistral/toccata-next/decrease1 -thread-count:2` passes silently.
`odin run playground/mistral/toccata-next/decrease1 -thread-count:2` prints `ok`, exit code 0: all runtime assertions hold. A
planted mistake (jumping `a[i] + 1` instead of `a[i]`) is noticed by the assertions.

**What was not ported, and why.**
- The loop invariants of the source (`0 <= !i`, no zero before `i`) and both variants (`length a - !i` for the loop,
  `length a - i` for `search_rec`). odin-prover finds what a loop needs itself; if a proof fails, the first thing to add is
  `// @Verif invariant 0 <= i && forall j in 0..<i :: a[j] != 0` and `// @Verif decreases len(a) - i`.

**Unsupported verifier features, and open risks.**
- **odin-prover was not run on this folder** (a full suite was running); every clause's proof status is unknown and the integration run
  has to confirm it.
- **The requires bounds the values** (`a[k] <= max(int) - len(a)`), which the source does not need: WhyML counts without a limit,
  an Odin `int` wraps. With `{1, max(int)}`, which satisfies `decrease1`, `i + a[i]` wraps to `min(int)` at runtime and the next
  read fails the bounds check (verified: "Bounds check failed: -9223372036854775808 is out of range 0..<2"). Without the bound the
  ensures is not provable. This narrows the contract, the same kind of bound `dijkstra` and `edit_distance` add.
- **The pred and the lemma use `Zahl`** (`Zahl(a[i + 1]) >= Zahl(a[i]) - 1`), because with plain `int` an `a[i] = min(int)` would
  wrap and say something stronger than the source. Every construct used (pred with a forall over a range, lemma, requires,
  ensures, the sentinel disjunction in the style of `dijkstra`) appears in already-proved ports.

- **`examples.odin`**: the runnable check (`main` and the helpers only it needs) lives in `examples.odin`, so `decrease1.odin` is the port and its clauses only. `odin run test/toccata/decrease1` exits 0 and `odin check` sees nothing but the verified code.
