# What was in the way

## Verification on 30 December 2026

4 of 4 declarations proved.

Summing by the number of free positions after the separator visits the same first red tiles in reverse order. A prefix recurrence now matches the loop. The count uses Odin signed word arithmetic and can wrap on large inputs.

## Earlier notes from the port

Notes from porting `verifythis_2018_le_rouge_et_le_noir_1`. The small lemma is **proved**, the counting loop is
**not proved**.

- **The whole proof is about finite sets of sequences**: `sets : array (fset coloring)` with `cardinal`, `map`, `union` and `disjoint_union`, and the count of the original is `cardinal (sets[i])`. 1prover has neither sets nor sequences of variable length, so the port keeps the recurrence `count[i] = count[i-1] + sum_{k=3..i-1} count[i-k-1] + 1` and states it as `colorings` and `parts`.
- **The step of the recurrence needs the sum over k**: 1prover says `'invariant count[i] == colorings(i - 1) + parts(i, k - 1)' isn't kept by an iteration`. It would need to unfold `parts` one term per round, which is exactly what the original does with a set union per k.
- The numbers of the original are the ones here: 1, 1, 1, 2, 4, 7, and `count[50] = 16475640049`.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./1prover test/toccata/verifythis_2018_le_rouge_et_le_noir_1 -all -no-cache -jobs:1 -budget:20000`

- `tilings` — **not proved** — maybe 'invariant count[i] == colorings(i - 1) + parts(i, k - 1)' isn't kept by an iteration
