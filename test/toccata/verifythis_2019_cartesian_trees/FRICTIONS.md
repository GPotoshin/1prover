# verifythis_2019_cartesian_trees

[verifythis_2019_cartesian_trees](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2019_cartesian_trees.en.html). The nearest smaller values with a stack, and the tree that they give.

## What was in the way

- The gallery's page calls `smaller_right` but doesn't show it. Here it is the mirror of `smaller_left`.
- -1 stands for the `None` of the original.
- `construct_dirs`, `traversal` and `in_order` have no contract about the tree.
