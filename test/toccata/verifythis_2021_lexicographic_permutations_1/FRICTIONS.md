# verifythis_2021_lexicographic_permutations_1

[verifythis_2021_lexicographic_permutations_1](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2021_lexicographic_permutations_1.en.html). The next permutation in lexicographic order.

## What was in the way

- The original has seven lemmas about how often something is in a sequence. Here that is `is_permutation`, and what a swap does to it is known.
- `for result < rows && next(a)` isn't possible, because `next` changes `a`: its result needs a name first.
