# snapshotable_trees

[snapshotable_trees](https://toccata.gitlabpages.inria.fr/toccata/gallery/snapshotable_trees.en.html). Trees that never change, an iterator over the left spine, and a snapshot that is the old tree.

## How it is proved

What `add` promises about the elements (`forall`) is enough for the order at the parent.

## What was in the way

- `next` promises `result == old(i.it).value`. Written as `result == i.it.value` it reads the iterator after the step, and 1prover said at once that this is wrong.
