# What was in the way

Notes from porting [conjugate](https://toccata.gitlabpages.inria.fr/toccata/gallery/conjugate.en.html): the conjugate of a partition, the same dots counted by columns. 1 proved in 0.1 s with one invariant, where the original has nine. 11 of 12 planted mistakes are noticed; without the first `n += 1` the inner loop does it.

- **`for a[n] == edge do n += 1`** has no bound in it. That n gets nearer to the end of a is guessed now, and that the part of b behind the loop is as before.
