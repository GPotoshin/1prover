# Recheck on 29 December 2026

All nine declarations prove. The tree bounds quantify over membership, so the exact membership postcondition of insertion establishes the parent ordering. The original search and insertion contracts are unchanged.

# What was in the way

[snapshotable_trees](https://toccata.gitlabpages.inria.fr/toccata/gallery/snapshotable_trees.en.html): applicative trees, an iterator over the left spine, and a snapshot that is the old tree.
- `NOT PROVED in bst_mem: maybe the return breaks 'ensures result == mem(x, t)'` and `NOT PROVED in bst_add: maybe the return breaks 'ensures bst(result)'` — `of the pred 'bst' this isn't proved: 'lt_tree(t.value, t.left)', but the rest is`. `add` and `contains` follow those two. The original's `lt_tree` is `forall y: elt. mem y t -> y < x` read through a `match`; as a structural `pred`, Z3 has to relate every element of a subtree to the value above it, and it does not.
- Proved: `spine`, `create_iterator`, `has_next`, `next`, `snapshot`, with the enumeration lengths `enum_length(result) == enum_length(e) + size(t)`. `next` promises `result == old(i.it).value`: written as `result == i.it.value` it reads the iterator after the move and is `wrong`.
- What it needs: a clause form that folds `forall y :: mem y t ==> ...` along the tree with the recursion of `bst_add`, and writing the `it` field of an `Iterator` a parameter points at.
