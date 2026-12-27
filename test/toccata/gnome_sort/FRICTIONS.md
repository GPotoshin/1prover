# What was in the way

Notes from porting [gnome_sort](https://toccata.gitlabpages.inria.fr/toccata/gallery/gnome_sort.en.html): sort by going back and forth, with a proof that it ends. @RESULT@

- **Why does it end?** `i` goes up and down. What gets smaller is the number of pairs in the wrong order, so two lemmas say what a swap does to it. They are proved by an induction that odin-prover finds.
- **The lemmas are about `is_swapped(a, b, p - 1, p)`, but nothing says that there was a swap.** `a[i - 1], a[i] = a[i], a[i - 1]` now states it if a lemma asks for it. Without that every use had to be written.
- **That the result is sorted and a permutation** needs no invariant.
