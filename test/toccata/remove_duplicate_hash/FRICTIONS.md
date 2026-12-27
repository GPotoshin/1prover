# What was in the way

[remove_duplicate_hash](https://toccata.gitlabpages.inria.fr/toccata/gallery/remove_duplicate_hash.en.html): duplicates dropped through a mutable set whose cardinal sizes the result.
- The `set.SetImp` is a `map[int]bool` here, and a clause can say little about it: `NOT VERIFIED in map_ins: assigning to a parameter isn't supported`, `NOT VERIFIED in map_len: the length of this isn't supported`, `NOT VERIFIED in clear: 'clear' of anything but a local dynamic array isn't supported`. So `cardinal s` became a counter, and the second pass uses a second map instead of clearing the first.
- `NOT PROVED in remove_duplicate: maybe 'invariant nodup(r, j)' isn't kept by an iteration` and `maybe an index of 'r' is out of bounds`: the missing link is the original's `forall x. mem x s <-> appears x r !j`.
- What it needs: `k in m`, `m[k]` and `len(m)` in clauses, and writing a map parameter.
