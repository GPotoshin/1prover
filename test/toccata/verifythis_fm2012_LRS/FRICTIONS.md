# What was in the way

Notes from porting [verifythis_fm2012_LRS](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_fm2012_LRS.en.html):
longest repeated substring through a suffix array, the Why3 source's modules LCP, SuffixSort, SuffixArray and LRS.

- Proved: `diff_char`, `lcp_succ`, `lcp` (76 ms), `compare` (2.5 s), `select` (78 ms) and `lcp_of` (5.6 s). The LCP part of
  the source is done.
- `NOT PROVED in sort: maybe 'invariant sorted_sub(a, data, 0, i)' isn't kept by an iteration` (566 s for that procedure),
  with `20000 runs of the code don't break it`. Why3 proves the same insertion sort from
  `sorted_sub a data.elts 0 j / sorted_sub a data.elts j (i+1)`; odin-prover unfolds `le`, which is `x = y || lt`, and `lt` is
  an `exists l` over the lcp, so the invariant about the sorted prefix does not survive the swap of `data[j-1]` and
  `data[j]`.
- `NOT PROVED in create: it relies on sort, and that isn't proved`, and `NOT PROVED in lrs: maybe the return breaks
  'ensures is_longest_common_prefix(a, start, start2, length)'`: both are downstream of `sort`, and `lrs` also needs the
  argument that the best lcp is between neighbours, which the source gets from `lcp_sym` and
  `le_le_longest_common_prefix`.
- What would lift it: a way to state that a predicate over two slices is a total order (a `lemma` chain odin-prover can use
  without unfolding `lt`), and instantiation of the `exists l` inside `lt` when the goal already has a concrete `l` from
  `is_longest_common_prefix`.
