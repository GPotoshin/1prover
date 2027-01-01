# verifythis_2017_pair_insertion_sort

[verifythis_2017_pair_insertion_sort](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2017_pair_insertion_sort.en.html). An insertion sort that inserts two elements at a time.

## What was in the way

- In the original the two elements are only in variables while the others move, so the array isn't a permutation then, and the invariant has to put them back. Here each move swaps, and `a[j + 1] == y && a[j + 2] == x` stays true. So every state is a permutation.
