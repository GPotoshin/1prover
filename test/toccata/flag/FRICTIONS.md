# flag

[flag](https://toccata.gitlabpages.inria.fr/toccata/gallery/flag.en.html). The Dutch national flag of Dijkstra. With one invariant. 13 of 13 planted mistakes are noticed.

## What was in the way

- **`is_permutation` ran in circles:** each new element gave another one to look at. These facts have a weight now, and that ends it.
- `0 <= b && b <= i && i <= r` isn't needed, 1prover finds it.
