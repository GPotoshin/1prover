# Recheck on 29 December 2026

All three declarations prove. Both branches of the specification consume a byte from the second string, so its remaining length suffices for termination. The new `drop_first` lemma shows why matching an equal byte immediately cannot lose an existing match. The specification still allows skipping the byte.

# What was in the way

Notes from porting [subsequence](https://toccata.gitlabpages.inria.fr/toccata/gallery/subsequence.en.html): is one string a subsequence of another. The code and the clauses are here; the proof is not.

- `NOT PROVED in aux`: the return breaks `ensures result == subseq(v, u, i, j)`. The recursive predicate `subseq` is defined with `decreases (len(v) - i) + (len(u) - j)`, and the procedure `aux` mirrors it with `decreases len(u) - j`. The proof cannot connect the procedure's recursion to the predicate's recursion: each recursive call of `aux` must be shown to match one step of `subseq`'s unfolding, and the case split (`v[i] == u[j]` vs not) is not visible to the prover.
- `NOT PROVED in is_subsequence`: it relies on `aux`, and that is not proved.
- What it would need: a lemma per case of `aux` connecting the procedure's return value to the predicate `subseq`, essentially reproving the predicate's definition inside the procedure's postcondition.
