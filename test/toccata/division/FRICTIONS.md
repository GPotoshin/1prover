# What was in the way

Notes from porting [division](https://toccata.gitlabpages.inria.fr/toccata/gallery/division.en.html): division by subtracting, and the one from Hoare's paper of 1969. @RESULT@

- **`result * b + r == a`** had to be written. Now what a loop adds to one variable while it takes something from another one is a guess.
- There is no clause apart from `requires` and `ensures`.
