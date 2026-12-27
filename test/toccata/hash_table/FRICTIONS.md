# What was in the way

Notes from porting [hashtbl_impl](https://toccata.gitlabpages.inria.fr/toccata/gallery/hashtbl_impl.en.html): a hash table with a list for every place, that grows. A `Maybe` is the answer of `find`. @RESULT@

- **`[]^Entry` was no type for a pred.** Only `[]int` and the like were. Now a slice or a map can have pointers in it.
- **`v if found else a Maybe(int)`** needed the same type on both sides. Now a value fits next to a `Maybe` of its type, as in Odin.
- **One invariant is left,** the one in `grow`, that says which entries have been moved: it is about two loops at once.
