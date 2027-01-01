# verifythis_2018_register_allocation

[verifythis_2018_register_allocation](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2018_register_allocation.en.html). Coloring an interference graph with registers.

## What was in the way

- The graph is a `[]bool` with `n * n` places and its vertices another one, where the original has sets and maps.
- Each slice that is written has to be disjoint from the others that are read. That is most of the requires.
- Here the vertices are taken in order, and not with `pick` and `coalesce`. Proved is that each one gets a register that exists.
