# What was in the way

Notes from porting `verifythis_2021_lexicographic_permutations_1`. `swap` is proved; `next`, `sort` and `permut` are not.

- **The step proofs of the original are about `occ` on sequences** (`occ_at`, `occ_split`, `occ_id`, `occ_none`) and about `is_permutation_of` on `seq elt`; odin-prover has `is_permutation` on slices and `count_equal(v, a, lo, hi)`, so the clauses are those instead of the seven lemmas.
- **`is_permutation(a, old(a))` after the swap of one pair and the reversal of a suffix is what fails**: the reversal preserves the multiset, and odin-prover has no lemma for it (`the return breaks 'ensures is_permutation(a, old(a))'`).
- **A call that changes a parameter needs its result named first**: `for result < rows && next(a)` gave `'next' changes one of its parameters, so its result needs a name first: value := next(a)`; the port writes `more := next(a)` before the loop.
- **`permut` needs `is_disjoint(a, out)`**, since it writes `out` while reading `a`.
