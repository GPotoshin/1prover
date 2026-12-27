# What was in the way

Notes from porting [generate_all_trees](https://toccata.gitlabpages.inria.fr/toccata/gallery/generate_all_trees.en.html): all binary trees with n nodes, each exactly once. @RESULT@

- **"None of the runs gets there" was wrong.** They got there, but a `forall t: ^Tree` is about more than what they can try. That is what it says now.
- **A `forall` inside of another one.** `forall k in 0..<i :: has_all(all[k], k)` has a `forall t` inside. Z3 only looked inside for a `k` that it found elsewhere, so it needed an `assert` with it or gave up after 20 s. Now it is said for all `k` and `t` at once, and takes 0.2 s.
- **`forall t :: is_in(t, l) == (size(t) == n)`** was used for every `t` that has a size, and so for `t.left`, `t.left.left` and so on. Now only for those that are in a list.
- **One invariant is left,** in the inner loop: which trees are in the list already.
