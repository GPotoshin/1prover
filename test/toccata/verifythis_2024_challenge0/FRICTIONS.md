# Recheck on 29 December 2026

All eight declarations prove. Split decreases the number of nodes. A child can have the same byte length as its parent when the sibling is empty. Concatenation only stores the left length as an integer, so only that length has to fit. The native examples exercise two descents past empty siblings.

# What was in the way

Notes from porting [verifythis_2024_challenge0](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2024_challenge0.en.html):
ropes with `concat`, `split`, `delete`, `insert` and the `is_short` merging of two leaves.

- Proved: `str_len` (2.3 s), `concat` (0.6 s) and `concat2` (0.7 s), so every clause of the first half of the source holds.
- `NOT PROVED in split: maybe the call of split makes nothing smaller`, on `a, b := split(rope.right, i - rope.weight)`,
  with `12219 runs of the code have ended, so probably a decreases or an invariant is missing`. The source's `decreases`
  is `variant { r }`, the rank of the rope in the sum type, which odin-prover has no counterpart for on a pointer tree; the
  port says `decreases rope_len(rope)` and the recursive call on a child that is a single node is not smaller in that
  measure (`rope_len` of the child is `rope_len` of the parent minus the sibling).
- `NOT PROVED in insert: maybe the call of concat breaks its 'requires rope_len(left) + rope_len(right) <= max(int)'`,
  `NOT PROVED in delete` and `NOT PROVED in test_delete`/`test_insert`: all downstream of `split`.
- What would lift it: a `decreases` that a recursive tree descent can prove, i.e. a height or a node count that the type
  gives for free, as Why3's structural `variant { r }` does. `-` also blocks: why3's `str = seq char` with `++` and
  `[.. i]`/`[i ..]`, which Odin's `string` cannot write (`strings.concatenate` is what the two short leaves use).
- Why3's `val predicate is_short` is abstract in the source; the port makes it "a leaf shorter than 8" (`SHORT`), which is
  the only property `concat2` uses.
