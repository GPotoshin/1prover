# What was in the way

## Recheck on 28 December 2026

All 17 declarations prove. The proof counts occurrences in both inputs separately, uses `count_append` to connect them to concatenation, and carries descending order through reverse merges. This avoids repeatedly building an intermediate list in the solver. See [the audit](../../STATUS.md) for individual verdicts.

## Earlier observations
Notes from porting [mergesort_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/mergesort_list.en.html). `chop` is proved; `merge`, `split`, `split_aux`, and the sorters are **not proved**.

- **`of the pred 'sorted' this isn't proved: 'l.value <= l.next.value', but the rest is`** — `sorted` as a recursive pred over `^List(int)` is not unfolded at the head of the list the way the Why3 `list.Sorted` clone's lemmas do it.
- **`split_aux` costs 111 s alone** and `split: 2 more checks aren't proved` — the `permut` relation here is "the same `count_of` every value", and pushing the front of one list onto another is the multiset step that does not go through.
- `permut`, `append` and `take` are preds over pointers, so Why3's `list.Permut` lemmas (`permut_append`, `permut_cons`) have no counterpart and the two `let rec lemma`s are the recursion those preds already are.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/mergesort_list -all -no-cache -jobs:1 -budget:20000`

- `merge` — **not proved** — maybe the return breaks 'ensures sorted(result)'
- `merge_aux` — **not proved** — maybe the call of merge_aux breaks its 'requires sorted(reverse(acc))'
- `merge_eff` — **not proved** — it relies on merge_aux, and that isn't proved
- `mergesort` — **not proved** — maybe the return breaks 'ensures permut(result, l)'
- `mergesort_ocaml` — **not verified** — it calls 'list_length' on line 239, which has no clauses, so it is executed there
- `rev_merge` — **not proved** — maybe the call of rev_merge breaks its 'requires sorted(reverse(accu))'
- `rev_merge_rev` — **not proved** — maybe the call of rev_merge_rev breaks its 'requires sorted(accu)'
- `rev_sort` — **not proved** — maybe the call of sort breaks its 'requires n <= length(l)'
- `sort` — **not proved** — maybe the call of rev_sort breaks its 'requires n <= length(l)'
- `split` — **not proved** — maybe the return breaks 'ensures 1 <= length(r1)'
- `split_aux` — **not proved** — maybe the return breaks 'ensures permut(append(r1, r2), append(l1, append(l2, l)))'
