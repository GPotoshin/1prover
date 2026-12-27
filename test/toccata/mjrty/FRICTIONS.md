# What was in the way

Notes from porting [mjrty](https://toccata.gitlabpages.inria.fr/toccata/gallery/mjrty.en.html), the majority vote of Boyer and Moore. 1 proved in 0.3 s, for elements of any type. The original
has four invariants, here two are left, and the second loop has none. 18 of 18 planted mistakes are noticed.

- **What is known about `count_equal` wasn't used for a new `x`.** "One element more" was only a fact if both counts were already there. Now a clause that counts up to `i + 1` is enough.
- **The loop that counts** (`if vote == winner do lead += 1`) needed an invariant. odin-prover finds that now: the number is `count_equal` of what the loop has seen.
- **An invariant inside of the loop** gave "there is no loop right below". Now it also says that it belongs above the `for`.
