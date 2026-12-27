# What was in the way

[schorr_waite](https://toccata.gitlabpages.inria.fr/toccata/gallery/schorr_waite.en.html): the marking loop that needs no stack.
- The algorithm: `NOT VERIFIED in schorr_waite: assigning to 'right' of something other than a local struct isn't supported`. Reversing `left`/`right` of the nodes it walks is the whole idea of the algorithm, and only a local struct may have its fields written (`mark_one`, which only reads and writes a mark of the node it was given, is proved).
- The contract: reachability is an `inductive path` (`path_nil`, `path_cons`) in the original, with `fset loc` ghost sets (`S.mem`, `cardinal`, `subset`). odin-prover has `pred` and `lemma`, no `inductive`, and a `pred` over a graph with cycles has nothing to decrease on.
- What it needs: writing a pointer field of a parameter, and an inductive reachability predicate over a graph.
