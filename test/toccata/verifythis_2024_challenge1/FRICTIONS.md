# What was in the way

Notes from porting [verifythis_2024_challenge1](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2024_challenge1.en.html):
copying an array in permuted blocks (`smart_array_copy_0`, `smart_array_copy_0b`, `copy_chunk`) and the lemmas the source
uses for it.

- Proved: `identity` (1.5 s), `permute` (21.8 s) and `copy_chunk` (113 ms), so the two `val`s the source leaves abstract
  and the inner copy loop are both checked against their contracts.
- `NOT PROVED in all_subsegments: maybe what it says isn't always true`, `it couldn't be tried: whether an input satisfies
  the requires can't be calculated`. This is the source's key lemma: if each of the `l` subsegments of a `k*l` chunk was
  copied, then the whole chunk was copied. Why3 proves it in one `assert` with Euclidean division and the inverse
  permutation; the port states it as a `lemma` with the same `requires`, and no prover finds the division argument.
- `NOT PROVED in smart_array_copy_0: maybe 'invariant forall jp in 0..<j :: copy(src, dst, start + sig[jp] * k, k)' isn't
  kept by an iteration` (257 s), and the same in `smart_array_copy_0b`, `it is proved if this doesn't overflow: 'k * l'`,
  `'sig[j] * k'`, `'i * l'`. Why3's int is unbounded; with Odin's `int` the index arithmetic of the port is only safe for
  bounded inputs, and the `use all_subsegments(...)` that should close the chunk is not proved either.
- Two things the source has and Odin cannot write: `permute` returns `(p, invp)`, two arrays, and calling a procedure
  that hands back two slices is refused (`a different number of names and results isn't supported`), so `permute` writes
  into two given slices instead; and the ghost arrays `p`/`invp` of `smart_array_copy_1` are not ported at all.
- What would lift it: the division lemma, `forall q r. r < k -> ...` instantiable from a concrete index, which is what
  `all_subsegments` needs, and index arithmetic that does not have to be re-justified against machine overflow.
