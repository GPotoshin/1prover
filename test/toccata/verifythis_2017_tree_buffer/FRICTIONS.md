# What was in the way

Notes from porting `verifythis_2017_tree_buffer`. `empty`, `add`, `rt_empty` are **proved**; the rest is **not proved**.

- **The model of the buffer is a ghost field in Why3** (`ghost b: buf 'a`), and the invariant ties `take len (xs ++ ys)` to `take len b.xs`. Here `b` is a real field and the equation is `forall i in 0..<ch :: nth_l(xs, ys, i) == nth_of(b.xs, i)`; odin-prover reports `the return breaks 'ensures cat_ok(...)'` for `cat_add`, so the equation is statable but not kept.
- **`take` and `++` on lists have no counterpart**: `take_l` and `join_l` are recursive preds over `^List(int)`, and the built-in `list_length`/`list_element` are for slices, so `len_l` and `nth_of` are written out. It would need induction over those preds, which odin-prover only does for the sums it knows.
- **The queue of discarded lists is a `val to_delete` global**; here it is a stack of lists in a struct, and odin-prover says `the return breaks 'ensures 0 <= q.count'` when a pointer may be nil (`maybe a pointer is nil at its field 'count'`), so the ensures were dropped.
