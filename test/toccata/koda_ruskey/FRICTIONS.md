# koda_ruskey

[koda_ruskey](https://toccata.gitlabpages.inria.fr/toccata/gallery/koda_ruskey.en.html). All colorings of a forest in the order of Koda and Ruskey, each one exactly once.

## What was in the way

- **`sub` is an inductive relation in the original**, between a forest and a stack. Its rules are counted instead, see the comment at the top of the file.
- The ghost list of everything that was visited has no counterpart. So "each one exactly once" is said about the forest, and not about the sequence of outputs.
- The gallery checks the result with a product of sets. That part isn't proved, only run in `examples.odin`.
