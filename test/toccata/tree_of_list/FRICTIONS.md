# tree_of_list

[tree_of_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/tree_of_list.en.html). A list becomes a tree of the least height, for elements of any type. It was proved at the
first try and without a hint.

## What was in the way

- **There is no `++` for lists in clauses.** The original says that the elements of the tree followed by the rest are the list. Here the pred `rest` walks through the list with the tree, and gives the place
  where it ends.
