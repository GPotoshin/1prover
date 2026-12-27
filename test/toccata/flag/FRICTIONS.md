# What was in the way

Notes from porting [flag](https://toccata.gitlabpages.inria.fr/toccata/gallery/flag.en.html): the Dutch national flag of Dijkstra. 1 proved in 0.6 s with one invariant. 13 of 13 planted mistakes are noticed.

- **`is_permutation` ran in circles:** each new element gave another one to look at. These facts have a weight now, and that ends it.
- `0 <= b && b <= i && i <= r` isn't needed, odin-prover finds it.
