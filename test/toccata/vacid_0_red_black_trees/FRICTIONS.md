# What was in the way

Notes from porting [vacid_0_red_black_trees](https://toccata.gitlabpages.inria.fr/toccata/gallery/vacid_0_red_black_trees.en.html): red-black trees, and the VACID-0 map built on them. @RESULT@

- 10 of 20 proved (the tree's shape checks, the rotations' colours and the map's reading of a key). What is left is the balance and the search order: `:124: NOT PROVED in lbalance: maybe the return breaks 'ensures bst(result)'` and `:140: NOT PROVED in rbalance: ... 'ensures bst(result)'` — after a rotation, `bst` has to be re-established from the four nodes that moved, which needs a lemma about `forall` keys below and above a subtree (`:90: NOT PROVED in lt_left: maybe what it says isn't always true`, and lt_right, gt_left, gt_right likewise).
- `:193: NOT PROVED in add: maybe the return breaks 'ensures exists n: Zahl :: rbtree(n, result)'` is the black-height invariant, and `insert`, `replace`, `remove` follow from the three above (`:172: NOT PROVED in insert: it relies on lbalance, rbalance, and that isn't proved`).
- Why3's trees are values that share their subtrees; here a node is a `^Node` made with `new_clone` and never written into afterwards, which is the same thing, but odin-prover knows nothing about the contents of a `new_clone` beyond the clauses of the proc that made it.
