# mergesort_array

[mergesort_array](https://toccata.gitlabpages.inria.fr/toccata/gallery/mergesort_array.en.html). Merge sort on an array, from the top, from the bottom, and with the runs that are there.

## What was in the way

- **Two slices that are both used need `is_disjoint(tmp, a)`** if one of them is written. Why3 gets that from its contract about the permutation.
- **"The same elements between l and r"** is not "the same elements". A counterexample with `tmp = [0, 0]` and `a = [0, 1]` showed that. Now the clause counts between `l` and `r`, and `whole_permutation` makes one statement about the whole array from it.
- `split_counts` and `same_counts` are the other two lemmas.
