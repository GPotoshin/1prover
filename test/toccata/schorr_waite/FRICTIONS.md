# Recheck on 29 December 2026

Both declarations prove. A ghost stack describes the reversed links. The number of unmarked live nodes, stack depth and pending swing give a decreasing measure even on cycles. The public contract guarantees a marked root. The full reachability and edge restoration properties remain outside that contract.

# What was in the way

[schorr_waite](https://toccata.gitlabpages.inria.fr/toccata/gallery/schorr_waite.en.html): the marking loop that needs no stack.

- The algorithm: `NOT VERIFIED in schorr_waite: assigning to 'right' of something other than a local struct isn't supported`. Reversing `left`/`right` of the nodes it walks is the whole idea of the algorithm, and this port keeps `p` as a local `^Node`. A field written through a local pointer is refused; through a parameter it is supported (`mark_one`, which only writes the mark of the node it was given, is proved, and so is `p.next = q`).
- The contract: reachability is an `inductive path` (`path_nil`, `path_cons`) in the original, with `fset loc` ghost sets (`S.mem`, `cardinal`, `subset`). odin-prover has `pred` and `lemma`, no `inductive`, and a `pred` over a graph with cycles has nothing to decrease on.
- What it needs: writing a pointer field of a pointer held in a local, and an inductive reachability predicate over a graph.
