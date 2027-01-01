# dfs

[dfs](https://toccata.gitlabpages.inria.fr/toccata/gallery/dfs.en.html). Mark everything that can be reached in a graph. It also terminates, which the original leaves open. 7 of 7 planted mistakes are noticed.

## What was in the way

- **"There is a path" is a recursive set** like `reaches` in [combinators](../combinators/FRICTIONS.md).
- **An induction hypothesis was only about the same slice,** but `marked` is another one after the first call. Now it is about all slices of that length if the recursion changes one.
