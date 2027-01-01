# kmp

[kmp](https://toccata.gitlabpages.inria.fr/toccata/gallery/kmp.en.html). Searching a text with the table of Knuth, Morris and Pratt.

## Still open

- `initnext` is not proved: search budget exhausted
- `kmp` is not proved: maybe 'invariant forall k in 0..<i - j :: !matches(a, k, p, 0, m)' isn't kept by an iteration

## What was in the way

- **`is_next(p, k, next[k])` for all k** needs the lemma `next_is_maximal` of the original inside of the loop. Here it took almost five minutes without a proof, so it isn't there.
- The first invariant that was written was false: for `p = [0, 0]` there is a match of length one at offset one before the first round.
