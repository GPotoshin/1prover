# What was in the way
Notes from porting [just_join](https://toccata.gitlabpages.inria.fr/toccata/gallery/just_join.en.html). `ht` and `node` are proved; `rotate_left`, `rotate_right` and everything above them are **not proved**, and a whole-file `-all -no-cache` run does not finish inside a 280 s cap.

- **The `CRITICAL` postconditions are the cost.** Why3's comment on `join_right` says the rotated tree is only an AVL because of them, and they are the `match`-shaped statements `height result = height l || height result = height l + 1 && match result with N _ rl _ rr -> ...`; as the pred `height_kept_right` they quantify over `height` of the result at every step, which is what does not terminate.
- **`wf` is `t.h == height(t)` at every node**, so every `node`/`rotate_*` has to unfold the whole tree twice.
- The gallery listing also ends inside `delete` — `let l, _, r = split t x in` is the last line, so its body and the module's `end` are missing and the port's `delete` is the statement, not the original code.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/just_join -all -no-cache -jobs:1 -budget:20000`

- `delete` — **not proved** — it relies on join2, split, and that isn't proved
- `insert` — **not proved** — it relies on join, split, and that isn't proved
- `join` — **not proved** — maybe the return breaks 'ensures height(result) <= 1 + max(height(l), height(r))'
- `join2` — **not proved** — maybe the call of join breaks its 'requires lt_tree(x, r)'
- `join_left` — **not proved** — maybe the call of join_left breaks its 'requires lt_tree(x, r)'
- `join_right` — **not proved** — maybe the call of join_right breaks its 'requires tree_lt(l, x)'
- `rotate_left` — **not proved** — maybe the return breaks 'ensures bst(result)'
- `rotate_right` — **not proved** — maybe the return breaks 'ensures bst(result)'
- `split` — **not proved** — it relies on join, and that isn't proved
- `split_last` — **not proved** — maybe the return breaks 'ensures tree_lt(r, m)'
