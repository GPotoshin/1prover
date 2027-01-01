# tower_of_hanoi

[tower_of_hanoi](https://toccata.gitlabpages.inria.fr/toccata/gallery/tower_of_hanoi.en.html). The towers are lists whose head is the disk at the bottom.

## What was in the way

- `prepend` is given by two axioms in Why3. Here it is the recursion that they describe, and three lemmas say what it does to the size and to the order.
- `requires a.rod == prepend(n, s)` names the part `s` that stays, and the recursion is proved with that.
