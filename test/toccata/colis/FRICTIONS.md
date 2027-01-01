# colis

[colis](https://toccata.gitlabpages.inria.fr/toccata/gallery/colis.en.html). An interpreter for a small shell language, and that it does what its semantics says.

## How it is proved

The short case of `three_or_from_left` takes the real result as the witness. The other case still covers all pairs of results in between.

## What was in the way

- `split` and `run_builtin` are trusted: they are about the outside world.
- The semantics is a set of rules. `one_result` says that a program has only one result.
- The interpreter calls itself in a circle, and each procedure depends on the others. With a small budget some of them stay open.
