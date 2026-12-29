# Recheck on 29 December 2026

Both procedures prove. Explicit wraparound at the first and last indices avoids modular arithmetic. Before restoring the links the proof checks that the saved predecessor is last and the removed element is absent from the circle.

# What was in the way

Notes from porting [verifythis_2015_dancing_links](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2015_dancing_links.en.html). 1 proved (`remove`), 1 not proved. The two arrays `prev` and `next` are Why3's `type dll = { prev: array int; next: array int; ghost n: int }`.

- **Two slices written in one proc need to be disjoint**, and odin-prover names the pair it wants: ```changing a slice without 'requires is_disjoint(prev, next)', because they may overlap, isn't supported```, then ```'requires is_disjoint(prev, s)'```, then `next, s`. All six requires are now written.
- `remove` proves. `put_back` does not: ```NOT PROVED in put_back: maybe the return breaks 'ensures is_list_cons(prev, next, i, s)' / it couldn't be tried: none of 129599 inputs satisfies the requires```. My first `is_list_cons` compared an index against an element and odin-prover caught it as `WRONG ... with prev = [0, 0, 2, 2, 0, 0], next = [0, 0, 2, 2, 0, 0], i = 3, s = [2]`, which is how the mistake was found; the rewritten one is right but the requires is now too tight for the sampler to reach.
- **Why3's `seq int` is a slice here**, so `is_list` says the circle with `(k + len(s) - 1) % len(s)` instead of `nth s (if k = 0 then S.length s - 1 else k - 1)`. `S.cons` became `is_list_cons`, a separate pred.
