# What was in the way

Notes from porting [binomial_heap](https://toccata.gitlabpages.inria.fr/toccata/gallery/binomial_heap.en.html), Okasaki's heaps. 14 proved in 1 s, with what the original says about the
size: a tree of rank k has 2^k nodes, and a heap of n trees at least 2^n - 1. The only hints are two `use` of the lemma that a rank is the length of a list, and two `assert` in the
lemma about the size of a heap.

- **`a.rank + 1` could overflow.** A list can't be longer than memory, but odin-prover knew that only for `t` and not for `t.children`.
- **`power(h.rank + 1) == 2 * power(h.rank)` was false in a clause** for the largest `int`, and I made that mistake three times. Now what is calculated for a parameter that is a `Nat` or a `Zahl` is
  exact, so it means what it says.
- **"it doesn't happen with up to 3 rounds of every loop"** was said about procedures without a loop. Now it's about calls there.
- **A proof that only worked by luck.** `size_of_heap` was proved without the two `assert`, but it took 28 s of work, and with some random numbers it wasn't proved at all. It needs a product, two other lemmas
  and the induction at once. With the steps written down it takes 1 to 5 s with every seed that I tried. `-stable` finds such proofs.
