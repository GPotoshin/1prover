# What was in the way

Notes from porting [tower_of_hanoi](https://toccata.gitlabpages.inria.fr/toccata/gallery/tower_of_hanoi.en.html). 1 proved (`move`), 2 not proved, nothing found wrong. The tower is a list whose head is the bottom disk, as in the original.

- **`&Struct{...}` in a body isn't supported** — `'&' on this type isn't supported`. The idiom is `new_clone(Disk{...})`, which is what `move` and the recursive call use. Inside a *pred* body `&Disk{...}` is fine, so `cons` stays.
- **A pred can't be called from the code**: `hanoi_rec(a, c, b, n - 1, cons(n, s))` gave `calling 'cons', which isn't a procedure with clauses, isn't supported`. The Odin expression is inlined instead.
- **The type invariant has to be a requires.** Without `sorted_rod(a.rod) && sorted_rod(b.rod) && sorted_rod(c.rod)` — Why3's `invariant { sorted rod }` on the record — odin-prover reports `WRONG in hanoi_rec: the call of hanoi_rec breaks its 'requires c.rod == nil || c.rod.value > n'`. With it there is no counterexample left: `only 174 of 53579 inputs satisfy the requires, and with these the code doesn't break it`.
- **`prepend` is axiomatic in Why3** (`function prepend` with only `prepend_def_zero`/`prepend_def_succ`), so it is the recursion those axioms describe. `hanoi_rec` then needs the induction the original gets from `variant { t }`: `maybe the call of hanoi_rec breaks its 'requires a.rod == prepend(n, s)'` / `about move the proof only knows what the ensures says`. A `prepend(length(l), nil) == l` lemma is the missing link.
- **A loop variable named in the invariant isn't in scope**: `maybe 'invariant n + length(d) == length(a.rod)' isn't kept by an iteration ... it is proved if this doesn't overflow: 'n += 1' on line 80`.
