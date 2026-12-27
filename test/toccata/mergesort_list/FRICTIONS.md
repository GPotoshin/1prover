# What was in the way
Notes from porting [mergesort_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/mergesort_list.en.html). `chop` is proved; `merge`, `split`, `split_aux`, and the sorters are **not proved**.

- **`of the pred 'sorted' this isn't proved: 'l.value <= l.next.value', but the rest is`** — `sorted` as a recursive pred over `^List(int)` is not unfolded at the head of the list the way the Why3 `list.Sorted` clone's lemmas do it.
- **`split_aux` costs 111 s alone** and `split: 2 more checks aren't proved` — the `permut` relation here is "the same `count_of` every value", and pushing the front of one list onto another is the multiset step that does not go through.
- `permut`, `append` and `take` are preds over pointers, so Why3's `list.Permut` lemmas (`permut_append`, `permut_cons`) have no counterpart and the two `let rec lemma`s are the recursion those preds already are.
