# sf

[sf](https://toccata.gitlabpages.inria.fr/toccata/gallery/sf.en.html). Three loops of Software Foundations.

## Still open

- `sqrt` is not proved: maybe 'invariant 0 <= z2' isn't kept by an iteration

## What was in the way

- `factorial` moves one factor after the other from `fact(z2)` into `y2`, so the pred has to be opened at the current number.
- `sqrt` is proved in 3 s alone. With many other proofs at the same time it can stay open.
