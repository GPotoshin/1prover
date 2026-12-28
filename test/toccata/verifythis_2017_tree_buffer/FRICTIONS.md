# What was in the way

Notes from porting `verifythis_2017_tree_buffer`. `empty`, `add`, `rt_empty` are **proved**; the rest is **not proved**.

- **The model of the buffer is a ghost field in Why3** (`ghost b: buf 'a`), and the invariant ties `take len (xs ++ ys)` to `take len b.xs`. Here `b` is a real field and the equation is `forall i in 0..<ch :: nth_l(xs, ys, i) == nth_of(b.xs, i)`; odin-prover reports `the return breaks 'ensures cat_ok(...)'` for `cat_add`, so the equation is statable but not kept.
- **`take` and `++` on lists have no counterpart**: `take_l` and `join_l` are recursive preds over `^List(int)`, and the built-in `list_length`/`list_element` are for slices, so `len_l` and `nth_of` are written out. It would need induction over those preds, which odin-prover only does for the sums it knows.
- **The queue of discarded lists is a `val to_delete` global**; here it is a stack of lists in a struct, and odin-prover says `the return breaks 'ensures 0 <= q.count'` when a pointer may be nil (`maybe a pointer is nil at its field 'count'`), so the ensures were dropped.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/verifythis_2017_tree_buffer -all -no-cache -jobs:1 -budget:20000`

- `cat_add` — **not proved** — maybe the return breaks 'ensures cat_ok(result.ch, result.xs_len, result.xs, result.ys, result.b)'
- `cat_get` — **not proved** — maybe the return breaks 'ensures result == get_l(c.b)'
- `get` — **not proved** — maybe the return breaks 'ensures result == get_l(b)'
- `rt_add_full` — **not proved** — maybe the return breaks 'ensures rt_ok(c.ch, c.xs_len, c.xs, c.ys, c.b)'
- `rt_get` — **not proved** — maybe the return breaks 'ensures result == take_l(ch, join_l(xs, ys))'
