# What was in the way

Notes from porting [coincidence_count_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/coincidence_count_list.en.html): the same for two lists and any order. 2 proved in 0.1 s without a hint. 3 of 3 planted mistakes are noticed.

- **The call `coincidences(a.next, b, less)`** made one of two pointers smaller, and odin-prover only tried a single one. Now it also tries two in lexicographic order.
