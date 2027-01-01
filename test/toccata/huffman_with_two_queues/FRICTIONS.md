# huffman_with_two_queues

[huffman_with_two_queues](https://toccata.gitlabpages.inria.fr/toccata/gallery/huffman_with_two_queues.en.html). The two queues of the merge, and the sum of the weights at the end.

## What was in the way

- A queue is a buffer with an index for its head, so one step changes four numbers at once. That what is left of a sorted buffer is sorted is a lemma in the original.
- All weights are at least 0 and their sum fits in an `int`. Why3 doesn't need to say that.
