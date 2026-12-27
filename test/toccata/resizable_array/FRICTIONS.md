# What was in the way

[resizable_array](https://toccata.gitlabpages.inria.fr/toccata/gallery/resizable_array.en.html): a record with `dummy`, `length` and room that doubles.
- Every procedure: `NOT VERIFIED in make_rarray: 'RArray', because it has the field 'data' of a type that can't be in a struct (like a slice), isn't supported`. The original's `rarray` *is* a record with its array inside, which is the point of the example.
- What it needs: a slice or `[dynamic]int` as a struct field, with `old(r.data)` and store facts about it — odin-prover has both for a slice parameter, and `binary_heaps` proves heapsort over a local `[dynamic]int`. The clauses are written and would then be checked.
- `make` and `append` are called `make_rarray` and `append_to` here, or Odin's own `make` and `append` would be hidden.
