# What was in the way

[schorr_waite_via_recursion](https://toccata.gitlabpages.inria.fr/toccata/gallery/schorr_waite_via_recursion.en.html): nodes are blocks of children, and `aux` is the descent.
- `NOT VERIFIED in body: 'Node', because it has the field 'kids' of a type that can't be in a struct (like a slice), isn't supported` — a block is a `[dynamic]^Node`; `NOT VERIFIED in body: 'Marking', because it has the field 't' of a type that can't be in a struct (like a slice)`. `aux` and `schorr_waite` fail the same way.
- Beyond that, `well_colored_on` needs `inductive path memory (x y: loc)`, `fset loc`, and a `color` that is `White | Black (option int)`, read by a `match` in every clause.
- What it needs: a dynamic array inside a struct, a pointer to a pointer, and an inductive reachability predicate. The code is the original's and the example runs: the tree, the 3-cycle and a childless node all come out black.
