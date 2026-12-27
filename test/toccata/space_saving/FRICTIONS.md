# What was in the way

[space_saving](https://toccata.gitlabpages.inria.fr/toccata/gallery/space_saving.en.html): `k` counters stand for the values seen most often.
- The original reads an endless stream (`while true ... diverges`) of a ghost `s` with `occ x s 0 n`; a slice stands for the stream here and `count_equal` for `occ`, and the contract says the same: any `y` with `k * count_equal(s, y, 0, len(s)) > len(s)` is among the counters.
- `minimum`, `find` and `increment` are proved. The main loop is not: `NOT PROVED in space_saving: maybe 'invariant forall i in 0..<k :: c[i] >= 0' isn't kept by an iteration` (`it is proved if this doesn't overflow: 'old(c[i]) + 1'`) and `maybe the return breaks 'ensures forall y: int :: k * count_equal(...) > len(s) ==> (exists i in 0..<k :: e[i] == y)'`.
- What it needs: that `occ` is additive over the stream, a lemma about `count_equal` that is not built in, plus an overflow bound on the counters.
