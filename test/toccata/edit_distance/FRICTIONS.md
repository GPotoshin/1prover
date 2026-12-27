# What was in the way

Notes from porting [edit_distance](https://toccata.gitlabpages.inria.fr/toccata/gallery/edit_distance.en.html): with how many insertions and deletions does one string become the other? @RESULT@

- **`len("") == 0`** wasn't known for a string that is written out as an argument, and `a[0:] == a` wasn't either.
- **A `forall` about `row[j]` wasn't used**, because Z3 only looked for terms with a sum in them, and it hardly ever finds these. Now what is read from an array is always something to look for.
- **What odin-prover says is right:** `min(row[j], row[j + 1]) + 1` could overflow. So there is the lemma `is_small`. The original counts without a limit.
