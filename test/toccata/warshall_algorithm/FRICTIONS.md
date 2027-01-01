# warshall_algorithm

[warshall_algorithm](https://toccata.gitlabpages.inria.fr/toccata/gallery/warshall_algorithm.en.html). The transitive closure of a graph with three loops.

## Still open

- `transitive_closure` is not proved: search budget exhausted

## What was in the way

- A path through the first k vertices is a pred with `k` in it. The inner loops change the matrix while they read it, so a row and a column belong to two values of `k`. That this makes no difference is the step that is missing.
