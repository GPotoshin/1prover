# verifythis_fm2012_LRS

[verifythis_fm2012_LRS](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_fm2012_LRS.en.html). The longest substring that is there twice, with a suffix array.

## Still open

- `sort` is not proved: search budget exhausted
- `create` is not proved: without sort

## What was in the way

- The part about the longest common prefix is done.
- **The order of the suffixes** is `x == y || lt(...)`, and `lt` has an `exists` about the length of the common prefix. The insertion sort needs that this is a total order, and each swap opens it again. `create` and `lrs` depend on the sort.
