# vacid_0_red_black_trees

[vacid_0_red_black_trees](https://toccata.gitlabpages.inria.fr/toccata/gallery/vacid_0_red_black_trees.en.html). Red-black trees, and the VACID-0 map built on them.

## What was in the way

- Why3's trees are values that share their subtrees; here a node is a `^Node` made with `new_clone` and never written into afterwards, which is the same thing, but 1prover knows nothing about the contents of a `new_clone` beyond the clauses of the proc that made it.
