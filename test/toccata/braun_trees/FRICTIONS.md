# braun_trees

[braun_trees](https://toccata.gitlabpages.inria.fr/toccata/gallery/braun_trees.en.html). Heaps where every left subtree has as many nodes as the right one or one more, with the size in O(log² n) from Okasaki.
No procedure needs a hint. The three lemmas are what the original proves too.

## What was in the way

- **`add`, `extract`, `replace_min` and `merge` weren't proved**, each after 16 to 33 s. That the root of a new tree isn't too small follows from "it is one of the elements", but the ensures says `forall y: int ::
  count(result, y) == ...`, and nothing told Z3 to look at `y = result.value`. Now every call is also looked at for the fields of the node that it returns, and for its other results. That takes 0.2 to 0.8 s.
- **1prover was right about `1 + 2 * m`:** it can overflow. Nothing is ever changed here, so two subtrees can be the same one, and 64 nodes are enough for a tree with 2^64 - 1 elements. `size(t) <= max(int)` has to be
  required.
