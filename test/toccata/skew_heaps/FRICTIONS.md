# skew_heaps

[skew_heaps](https://toccata.gitlabpages.inria.fr/toccata/gallery/skew_heaps.en.html). Skew heaps, and a sort with them.

## What was in the way

- After each insertion `count(t, y)` has to agree with `count_equal(a, y, 0, i)` for every `y`, also for numbers that are there twice.
