# verifythis_2021_dll_to_bst

[verifythis_2021_dll_to_bst](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2021_dll_to_bst.en.html). From a doubly linked list to a balanced search tree, without new nodes.

## What was in the way

- The nodes are indices in two slices, and -1 is the null.
- Proved is the length of a list whose links go forward. `dll_to_bst` and `inorder` have no contract: the original uses sequences of locations and trees of them.
