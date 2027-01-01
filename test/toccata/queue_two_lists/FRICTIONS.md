# queue_two_lists

[queue_two_lists](https://toccata.gitlabpages.inria.fr/toccata/gallery/queue_two_lists.en.html). A queue in two lists, the newest entries backwards in `front` and the oldest in `rear`.

## How it is proved

`peek` now requires a non-nil queue before testing its rear link. `length_of` requires the total to fit in an Odin `int`. The reverse loop tracks the unprocessed suffix and the reversed prefix, which also settles `pop` and `transfer`.

## What was in the way

- `length_of` is only overflow: `:106: ... maybe the return breaks 'ensures result == size(q)'` with `it is proved if this doesn't overflow: 'count(q.front) + count(q.rear)'`.
- Why3 keeps the whole sequence as a ghost field of the record, with three invariants of the abstract type; here the sequence is the two preds `size` and `item`, and the third invariant (a queue with entries has a rear) is a `requires` of `transfer`.
