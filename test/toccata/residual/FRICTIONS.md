# residual

[residual](https://toccata.gitlabpages.inria.fr/toccata/gallery/residual.en.html). Regular expressions with the residuals of Brzozowski.

## Still open

- `accepts_epsilon` is not proved: maybe the return breaks 'ensures forall w: string, from: Zahl :: result == mem_r(w, from, from, r)'
- `residual` is not proved: maybe the return breaks 'ensures forall w: string :: mem_w(w, result) == mem_first(c, w, r)'
- `decide_mem` is not proved: maybe 'invariant forall from: Zahl :: mem_r(w, from, len(w), r2) == mem_r(w, from, len(w), r)' isn't kept by an iteration

## What was in the way

- `mem_r` says which words an expression has. The constructors are proved from their clauses. What a residual has is an induction over the expression for every word at once, and that isn't found.
- `decide_mem` takes one letter after the other and depends on `residual` and `accepts_epsilon`.
