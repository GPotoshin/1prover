# What was in the way

Notes from porting [huffman_with_two_queues](https://toccata.gitlabpages.inria.fr/toccata/gallery/huffman_with_two_queues.en.html): the two queues of the merge, and the sum of the weights at the end.

- odin-prover says `NOT PROVED in huffman_coding: maybe 'invariant sum_range(x, x_from, x_len) + sum_range(y, y_from, y_len) == sum_range(s, 0, len(s))' doesn't hold before the loop`, with `20000 runs of the code don't break it, so it may be right and only need another clause`.
- What it needs: Why3's three lemmas about `snoc` and `sorted` (`add_last`, `sorted_tail`, `sorted_tail_tail`) have no counterpart here. In Odin a queue is a buffer with a head index, so a step of the loop changes `x_from`, `y_from`, `x_len` and `y_len` at once, and nothing tells the prover that a suffix of a sorted buffer is sorted, or how `sum_range` moves when its bounds do.
- The overflow of `int` adds a clause Why3 does not have: `requires sum_range(s, 0, len(s)) <= max(int)` and every weight `>= 0`. That is enough to stop the counterexamples, not to finish the proof.
