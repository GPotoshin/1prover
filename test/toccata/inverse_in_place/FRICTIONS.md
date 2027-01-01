# inverse_in_place

[inverse_in_place](https://toccata.gitlabpages.inria.fr/toccata/gallery/inverse_in_place.en.html). Inverting a permutation in place, algorithm I of Knuth 1.3.3, page 176.

## Still open

- `inverse_in_place` is not proved: maybe 'invariant i <= m' doesn't hold before the loop

## What was in the way

- The original keeps six things in its loop invariant, and some of them are about the array at the beginning of the procedure. The inner loop marks what it has passed with negative numbers, so what is known about `a` and about `old(a)` has to be separated element by element. That isn't found.
- `decreases numof(a, 0, n)` counts the elements that aren't negative, as in the original.
