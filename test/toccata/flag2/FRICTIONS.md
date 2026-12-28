# What was in the way

Notes from porting [flag2](https://toccata.gitlabpages.inria.fr/toccata/gallery/flag2.en.html): the same with the number of elements of each color. 2 proved in 1.9 s with two invariants. 13 of 13 planted mistakes are noticed.

- **The own `count` isn't the built-in `count_equal`,** and all that odin-prover knows is about that one. A lemma of one line says that they are the same.

## Search with a 5,000 ms budget on 28 December

The verifier still needs an array index bound inside `dutch_flag`.
Ordering the color partitions alone does not justify accessing `a`.
