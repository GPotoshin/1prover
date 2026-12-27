# What was in the way

Notes from porting [pancake_sorting](https://toccata.gitlabpages.inria.fr/toccata/gallery/pancake_sorting.en.html): sorting by turning over the top few pancakes. @RESULT@

- `flip` reverses a[i..] with swaps from both ends, and the invariant that says what both ends look like is not kept: `pancake_sorting.odin:38: NOT PROVED in flip: maybe 'invariant flip_after(a, old(a), i, k)' isn't kept by an iteration`, and then `:41: ... maybe the return breaks 'ensures flipped(a, old(a), i)'`. After a swap, four ranges of `old(a)` have to be re-established at `k + 1`, and the middle range shrinks by two; that is arithmetic on ranges of a slice that odin-prover handles by case analysis of `j` against `i + k`, which Z3 gives up on.
- `pancake_sort` needs the same plus what the inner loop gives: `:53: NOT PROVED in pancake_sort: maybe 'invariant forall j1 in 0..<i, j2 in i..<len(a) :: a[j1] >= a[j2]' isn't kept by an iteration`, where the proof has to know that the biggest element of a[i..] ends up at i after the two flips.
- The clauses that only need `is_permutation` are stated and hold; the folder is slow (57 s) because of the range quantifiers.
