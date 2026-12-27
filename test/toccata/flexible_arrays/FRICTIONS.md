# What was in the way

Notes from porting [flexible_arrays](https://toccata.gitlabpages.inria.fr/toccata/gallery/flexible_arrays.en.html): arrays that grow and shrink at both ends, as Braun trees. @RESULT@

- **A polymorphic procedure couldn't be used in a clause.** `get(result, k)` is the clearest way to say what `set` does. Now it can, for the same type parameters.
- **It says `size(t) <= max(int)`.** Two trees can share a part, so a tree can have more elements than an `int` counts, although it fits in memory. odin-prover was right, but only said that it isn't proved. Now it says that `k` goes up to `size(t)`, that this could be more than `max(int)`, and that a `requires` can exclude it.
- **A wrong remark:** "about `get` the proof only knows what its ensures says", but its body is known too. It is gone.
