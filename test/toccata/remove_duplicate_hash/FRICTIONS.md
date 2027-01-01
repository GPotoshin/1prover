# remove_duplicate_hash

[remove_duplicate_hash](https://toccata.gitlabpages.inria.fr/toccata/gallery/remove_duplicate_hash.en.html). The same with a set of what was seen.

## What was in the way

- The set is a `map[int]bool`, and its number of keys is the length of the result. In the first version that was a counter and a second map, because clauses could say little about maps. Now `v in seen` is enough.
