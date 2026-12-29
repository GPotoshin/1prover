# Recheck on 29 December 2026

The deletion proof passes. An in-order address map and subtree intervals witness a finite, strictly ordered search tree. The proof removes index zero, keeps every remaining key and verifies the new tree by clipping those intervals. The native examples also check that the minimum's right subtree replaces it through the original parent address.

# What was in the way

Notes from porting [verifythis_fm2012_treedel](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_fm2012_treedel.en.html):
cutting the smallest node out of a binary search tree by walking down its left spine.

- `NOT VERIFIED in search_tree_delete_min: assigning to 'left' of something other than a local struct isn't supported`,
  on `pp.left = tt`, the one line of the algorithm that re-links the tree. odin-prover supports the *read* of a field through a
  pointer but not the write, so the C code cannot be stated at all. This is not specific to this folder: the already
  ported `test/toccata/schorr_waite` gets `NOT VERIFIED in schorr_waite: assigning to 'right' of something other than a
  local struct isn't supported` for `t.right = q`, from the same rule.
- What would lift it: a model of the heap whose cells can be written — Why3's own answer, `map loc node` plus
  `set_left (p: loc) (v: loc)`, which the source uses for exactly this reason. A `[]Node` arena whose fields can be
  assigned would do, if `mem[p].left = v` were supported.
- Everything else is written and does parse: `bst`, `count_key` and `min_key` as preds, and the contract that the result is
  a search tree, that `m` is the smallest key, and that exactly that key went away (`count_key` one lower at `m`, nothing
  below `m` in either tree). `odin run` on the folder checks the same three trees the source's bench uses and passes.
- One earlier version quantified `forall k in min(int)..=max(int)` over every key of an int, and that made odin-prover run for
  4981 s and end with `NOT VERIFIED in search_tree_delete_min: odin-prover or Z3 crashed`. Quantifying over 2^64 values is what
  did it; the clause is now about `0 ..< m` only.
