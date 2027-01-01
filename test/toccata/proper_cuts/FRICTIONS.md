# proper_cuts

[proper_cuts](https://toccata.gitlabpages.inria.fr/toccata/gallery/proper_cuts.en.html). All ways to cut a list in two, as a list of pairs.

## What was in the way

- `cons_all` puts one element in front of every left half. That the cuts stay different is one of its ensures, and it is the induction that Why3 does with the contract of `map`.
