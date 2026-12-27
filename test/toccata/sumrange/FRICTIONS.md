# What was in the way

Notes from porting [sumrange](https://toccata.gitlabpages.inria.fr/toccata/gallery/sumrange.en.html): range sum queries with a cumulative array. One of five procedures is proved; the rest are not.

- `NOT PROVED in query`: the invariant `s == sum(a, i, k)` is not kept by an iteration. The recursive predicate `sum` unfolds from the left (`sum(a, i, j) = a[i] + sum(a, i+1, j)`), but the loop accumulates from the left too (`s += a[k]`), and the proof cannot connect the two.
- `NOT PROVED in create`: the invariant `forall k in 0..<i :: s[k] == sum(a, 0, k)` is not kept. Same gap: the loop builds `s[i] = s[i-1] + a[i-1]` but the predicate `sum` is defined recursively and the connection is not made.
- `NOT PROVED in query_cumulative`: the return breaks `ensures result == sum(a, i, j)`. This is `c[j] - c[i]` where `c` is a cumulative array; the proof needs `sum(a, i, j) == sum(a, 0, j) - sum(a, 0, i)`, which is the lemma `sum_right` stated but not used.
- `NOT PROVED in update`: the invariant `forall k in 0..<j :: c[k] == sum(a, 0, k)` does not hold before the loop. The update changes `a[i]` and then adjusts `c[j]` for `j > i`; the invariant about the prefix before `i` is broken by the write to `a[i]`.
- What it would need: lemmas connecting the recursive `sum` predicate to iterative accumulation (essentially `sum` unfolded one step per iteration), and the subtraction lemma `sum(a, i, j) == sum(a, 0, j) - sum(a, 0, i)` applied explicitly.
