# What was in the way

Notes from porting `verifythis_2018_le_rouge_et_le_noir_1`. The small lemma is **proved**, the counting loop is
**not proved**.

- **The whole proof is about finite sets of sequences**: `sets : array (fset coloring)` with `cardinal`, `map`, `union` and `disjoint_union`, and the count of the original is `cardinal (sets[i])`. odin-prover has neither sets nor sequences of variable length, so the port keeps the recurrence `count[i] = count[i-1] + sum_{k=3..i-1} count[i-k-1] + 1` and states it as `colorings` and `parts`.
- **The step of the recurrence needs the sum over k**: odin-prover says `'invariant count[i] == colorings(i - 1) + parts(i, k - 1)' isn't kept by an iteration`. It would need to unfold `parts` one term per round, which is exactly what the original does with a set union per k.
- The numbers of the original are the ones here: 1, 1, 1, 2, 4, 7, and `count[50] = 16475640049`.
