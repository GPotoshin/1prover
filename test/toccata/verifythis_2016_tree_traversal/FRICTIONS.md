# verifythis_2016_tree_traversal

[verifythis_2016_tree_traversal](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2016_tree_traversal.en.html). The walk that marks a tree by rotating its nodes, and the walk in order with a stack.

## Still open

- `mark_tree` is not proved: maybe the return breaks 'ensures forall i in 0..<len(left) :: old(mark)[i] ==> mark[i]'
- `in_order` is not proved: maybe 'invariant forall i in 0..<n :: out[i] == nth_in_order(value, s, i)' isn't kept by an iteration

## What was in the way

- **`mark_tree` is about two states of the memory at once.** The original compares the pointers with the ones at the time when a frame of the recursion was opened, and keeps these frames in a ghost stack. `old` only knows the beginning of the procedure. So the contract says what it should, and why the rotations come back can't be said.
- **`in_order` is one step short.** `down_the_left` and `one_frame_on` say what one step does to the sequence that is left. Using one of them at the index of the invariant isn't found.
