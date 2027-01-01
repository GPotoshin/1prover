# foveoos11_challenge3

[foveoos11_challenge3](https://toccata.gitlabpages.inria.fr/toccata/gallery/foveoos11_challenge3.en.html). The two values that are in the array twice. `duplets` has the same problem with other loops.

## What was in the way

- The array has n + 2 elements and the values are below n. That two values repeat is a `requires` here, as in the challenge. What the loop has seen is `deja_vu[v] == (count_equal(a, v, 0, i) >= 1)`, and for each of the two results there is one invariant before and one after it was found.
