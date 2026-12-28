# What was in the way

Notes from porting [edit_distance](https://toccata.gitlabpages.inria.fr/toccata/gallery/edit_distance.en.html): with how many insertions and deletions does one string become the other? @RESULT@

- **`len("") == 0`** wasn't known for a string that is written out as an argument, and `a[0:] == a` wasn't either.
- **A `forall` about `row[j]` wasn't used**, because Z3 only looked for terms with a sum in them, and it hardly ever finds these. Now what is read from an array is always something to look for.
- **What odin-prover says is right:** `min(row[j], row[j + 1]) + 1` could overflow. So there is the lemma `is_small`. The original counts without a limit.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/edit_distance -all -no-cache -jobs:1 -budget:20000`

- `is_there` — **not proved** — maybe what it says isn't always true

## Search with a 5,000 ms budget on 28 December

The in-place row update in `distance` must preserve the already processed
suffix. For each `k` beyond `j`, the outstanding equality is
`row[k] == least(a[i:], b[k:])`.
