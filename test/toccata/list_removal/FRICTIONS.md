# What was in the way

[list_removal](https://toccata.gitlabpages.inria.fr/toccata/gallery/list_removal.en.html): removing one entry from a singly-linked list, twice.
- Both procedures: `NOT VERIFIED in remove1: assigning to 'next' of something other than a local struct isn't supported` (and the same for `remove2`). The original writes the list with `set prev (get curr)`; here the link to change is a field of a node a parameter points at, and only a local struct may have its fields written.
- What it needs: `p.next = q` for a pointer parameter, with a store fact against `old(p.next)` the way slices already get `is_permutation`/`count_equal`, so that `contains` and `length` survive the change. `first` (reading a field) is proved.
