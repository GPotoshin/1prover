# vacid_0_build_maze

[vacid_0_build_maze](https://toccata.gitlabpages.inria.fr/toccata/gallery/vacid_0_build_maze.en.html). A maze from a union-find.

## What was in the way

- `parent` can't be a field of a struct as long as the struct is changed, so it travels as a parameter, and `union_classes` returns the new number of classes.
- The original has a ghost graph. Here the invariant about the paths is about the union-find itself.
- Like the original the loop may never end, so the result says "if it terminates".
