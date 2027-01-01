# coincidence_count_list

[coincidence_count_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/coincidence_count_list.en.html). The same for two lists and any order. It needs no hint. 3 of 3 planted mistakes are noticed.

## What was in the way

- **The call `coincidences(a.next, b, less)`** made one of two pointers smaller, and 1prover only tried a single one. Now it also tries two in lexicographic order.
