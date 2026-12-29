# Recheck on 29 December 2026

All eleven declarations prove. `peek` now requires a non-nil queue before testing its rear link. `length_of` requires the total to fit in an Odin `int`. The reverse loop tracks the unprocessed suffix and the reversed prefix, which also settles `pop` and `transfer`.

# What was in the way

Notes from porting [queue_two_lists](https://toccata.gitlabpages.inria.fr/toccata/gallery/queue_two_lists.en.html): a queue in two lists, the newest entries backwards in `front` and the oldest in `rear`.

- 6 of 11 proved (push, clear, copy, is_empty, count, append_list; `create` takes a typeid that odin-prover cannot type, so it has no clause). What is left needs a proof about a list that is rebuilt: `queue_two_lists.odin:123: NOT PROVED in reverse: maybe 'invariant rev_prefix(old(l), k, result)' isn't kept by an iteration`, and `pop` and `transfer` follow from it (`:78: NOT PROVED in pop: it relies on reverse, and that isn't proved`).
- `peek` fails on the model of pointers, not on the queue: `:69: NOT PROVED in peek: maybe a pointer is nil at its field 'rear'`, although its `requires` says `q.rear != nil`: a `^List` read through a `^Queue` field loses that.
- `length_of` is only overflow: `:106: ... maybe the return breaks 'ensures result == size(q)'` with `it is proved if this doesn't overflow: 'count(q.front) + count(q.rear)'`.
- Why3 keeps the whole sequence as a ghost field of the record, with three invariants of the abstract type; here the sequence is the two preds `size` and `item`, and the third invariant (a queue with entries has a rear) is a `requires` of `transfer`.
