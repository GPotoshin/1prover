# dijkstra

[dijkstra](https://toccata.gitlabpages.inria.fr/toccata/gallery/dijkstra.en.html). Shortest paths without negative weights.

## What was in the way

- The original has seven lemmas and three nested invariants. Here there are two lemmas and one invariant for the main loop: a path to a vertex that isn't done is at least as long as the smallest distance that is open.
- **`requires` in other words is another proof.** The lemma wasn't proved while `none_is_nearer` was hidden in another pred, and takes 8 ms now that it stands there directly.
