# just_join

[just_join](https://toccata.gitlabpages.inria.fr/toccata/gallery/just_join.en.html). AVL trees where everything is made from `join`.

## What was in the way

- **What the rotated tree looks like** is an ensures in the original ("CRITICAL" in its comments), and here as well: `result.left == l && result.right == r` and the height.
- `lt_tree` and `tree_lt` are about all keys of a tree. Five small lemmas move such a limit to another number or to one key.
- The listing in the gallery ends inside of `delete`, so that one is written from its contract.
