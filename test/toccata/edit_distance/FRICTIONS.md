# edit_distance

[edit_distance](https://toccata.gitlabpages.inria.fr/toccata/gallery/edit_distance.en.html). With how many insertions and deletions does one string become the other?

## Still open

- `distance` is not proved: search budget exhausted

## What was in the way

- **`len("") == 0`** wasn't known for a string that is written out as an argument, and `a[0:] == a` wasn't either.
- **A `forall` about `row[j]` wasn't used**, because Z3 only looked for terms with a sum in them. Now what is read from an array is always something to look for.
- `min(row[j], row[j + 1]) + 1` could overflow, so there is the lemma `is_small`.
- **`distance` was proved before and isn't any more.** Its question for Z3 is the same, only the numbers in the names of the variables are others, and with these Z3 finds nothing.
