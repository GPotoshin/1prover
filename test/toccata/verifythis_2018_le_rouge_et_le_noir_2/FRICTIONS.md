# What was in the way

## Verification on 30 December 2026

7 of 7 declarations proved.

Summing by the number of free positions after the separator visits the same first red tiles in reverse order. A prefix recurrence now matches the loop. The count uses Odin signed word arithmetic and can wrap on large inputs.

## Earlier notes from the port

Notes from porting `verifythis_2018_le_rouge_et_le_noir_2`. `czero`, `cone`, `cmap`, `cadd` are **proved** (they are the
integer operations the ghost erasure leaves), the counting loop is **not proved**.

- **`cardinal 'a = { card: int; ghost cset: fset 'a }` has a finite set of sequences in it**, and `cmap` is proved with `bijection` and `bij_preserve` over fsets. Without the ghost set, `cmap` is the identity on the card and the bijection argument is only a comment.
- **The step is `1` not proved**: `'invariant count[i].card == colorings(i - 1) + parts(i, k - 1)' isn't kept by an iteration`, the same gap as in the first solution: one term of the sum per round, which needs `parts` unfolded.
- The second solution computes the same numbers as the first, and both agree with the property asked by the problem: `count[50].card = 16475640049`.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./1prover test/toccata/verifythis_2018_le_rouge_et_le_noir_2 -all -no-cache -jobs:1 -budget:20000`

- `tilings` — **not proved** — maybe 'invariant count[i].card == colorings(i - 1) + parts(i, k - 1)' isn't kept by an iteration
