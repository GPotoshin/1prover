# topological_sorting

[topological_sorting](https://toccata.gitlabpages.inria.fr/toccata/gallery/topological_sorting.en.html). Topological order with a depth-first search.

## How it is proved

Every place begins at -1. The search looks at finished vertices before it reports a circle, keeps the predecessors that have a place, and makes the number of unvisited vertices smaller.

## What was in the way

- The first version began with `next = 0` and didn't set the places. With `m = [0]` and no edges the requires of `dfs` was broken, and 1prover showed that.
