# optimal_replay

[optimal_replay](https://toccata.gitlabpages.inria.fr/toccata/gallery/optimal_replay.en.html). The distance from 0 to every point, when each one can be reached from a range of the ones before it.

## Still open

- `distance_all` is not proved: search budget exhausted
- `replay` is not proved: without distance_all

## What was in the way

- The distances are an inductive predicate in the original, and the recursive preds `reaches` and `distance` here.
- What everything rests on is an induction: each point below i has its smallest distance, and the way back through `g` is one step longer. That needs a lemma about `reaches`, and nobody has written it. `replay` depends on it.
