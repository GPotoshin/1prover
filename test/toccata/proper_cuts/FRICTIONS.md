# What was in the way

Notes from porting [proper_cuts](https://toccata.gitlabpages.inria.fr/toccata/gallery/proper_cuts.en.html): every way of cutting a list in two, as a list of pairs. @RESULT@

- `cons_all` (Why3's `map (cons x)`) is proved from its clause alone: `:73: NOT PROVED in proper_cuts_of: maybe the return breaks 'ensures proper_cuts(result, l)'` is the whole failure, and `cons_after` — the clause that says what the image of `map` is — carries it.
- What is missing is the step that combines the two: from `proper_cuts(pr, l.rest)` and `cons_after(pr, r, x)` to `proper_cuts(cons(Nil, l) :: r, l)`, i.e. that a pair of lists is a cut of `x :: l.rest` exactly when its left piece is `x :: s` and `(s, right)` is a cut of `l.rest`. Why3 proves that with `map`'s two ensures (`mem` and injectivity) plus induction over the list.
- `distinct_cuts` is in the clause and not proved either: it is an induction over the list of cuts inside the same clause.
