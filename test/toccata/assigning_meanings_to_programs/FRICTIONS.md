# assigning_meanings_to_programs

[assigning_meanings_to_programs](https://toccata.gitlabpages.inria.fr/toccata/gallery/assigning_meanings_to_programs.en.html). Two proofs from Floyd's paper of 1967: the sum of an array, and division by subtracting.

## What was in the way

- Floyd counts from 1, and so does the port: the loop reads `a[1]` to `a[n]`.
- **One invariant had to be written, for the sum**: `1 <= i && i <= n + 1 && s == sum_range(a, 1, i)`, the same as in Why3. Without the limits of `i` the end of the loop doesn't say that `i` is `n + 1`. The division needs nothing.
