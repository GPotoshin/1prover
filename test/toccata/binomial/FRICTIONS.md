# What was in the way

Notes from porting [binomial](https://toccata.gitlabpages.inria.fr/toccata/gallery/binomial.en.html) and [binomial_dp](https://toccata.gitlabpages.inria.fr/toccata/gallery/binomial_dp.en.html):
the binomial coefficients, calculated in three ways. 8 proved in 3 s. No lemma has a body, and each loop with a division needs one assert. 27 of 27 planted mistakes are noticed.

- **`k * comb(n, k) == comb(n, k - 1) * (n - k + 1)` took more than a minute and wasn't proved.** The strategy for products never used the hypothesis of the induction, and didn't know
  that `comb(n - 1, n - 1)` is 1. Now it does both, and the lemma takes 0.2 s. The other one went from 35 s to 1 s.
- **What must not overflow is part of the clauses.** The original has numbers of any size. Here `r * (n - i + 1)` has to fit into an `int`, and the clause that says so is the longest one.

## Search with a 5,000 ms budget on 28 December

The lemma `one_more_of_both` remained open. In `choose_from_the_bottom`
the outstanding assertion is the multiplication identity
`Zahl(r) * (n - k + i) == i * comb(n - k + i, i)`.
