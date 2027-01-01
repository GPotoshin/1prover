# insertion_sort_list

[insertion_sort_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/insertion_sort_list.en.html). Insertion into a sorted list, and the sort with it.

## What was in the way

- The head of `insert(x, r)` must not be below the element in front of it. The original gets that from its library for sorted lists, here it follows from the shape of `sorted_list` and the number of times each element is there.
