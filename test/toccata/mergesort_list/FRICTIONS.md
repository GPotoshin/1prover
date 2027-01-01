# mergesort_list

[mergesort_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/mergesort_list.en.html). Merge sort on lists, in the versions with and without an accumulator.

## How it is proved

The occurrences are counted in both inputs on their own, and `count_append` connects them. The reversed merges keep a descending order. That avoids building a list in between for the solver.
