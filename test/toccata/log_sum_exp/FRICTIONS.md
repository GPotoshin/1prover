# log_sum_exp

The accuracy of [log-sum-exp](https://toccata.gitlabpages.inria.fr/toccata/gallery/log_sum_exp.en.html). Before this 1prover had neither reals nor floats, so most of the work was in there.

## What was in the way

In the end there are 24 clauses for 7 procedures and 14 preds: 9 `requires`, 7 `ensures`, 7 `decreases` for recursive sums and one invariant. There
is no assert and no lemma. Why3 has 161 (42 `requires`, 56 `ensures`, 44 `assert`, 7 `variant`, 3 lemmas, 9 axioms) and 25 functions and predicates. Its
proof has 216 obligations for four SMT solvers and Coq, and takes 81 s. 1prover needs 0.7 s, or 2.4 s of work.

## What isn't the same

- Why3 proves it for any `eps`, and for any `exp` and `log` with a given error. Here it is about `f64` and Odin's `core:math`, with the numbers written
  in. The constants at the top of the file can be changed as long as they are true.
- The bound for `slse` is written as the errors of the terms plus one for each addition. That is the same number as Why3's closed form, only not
  multiplied out.
- Why3 calculates with floats that are never too large. 1prover does the same, and says so: "proved if no float is NaN or infinite".

## Solved in 1prover

1. **There were no reals and floats.** In a clause `Real` is an exact number, and `exp`, `ln`, `log2`, `sqrt` and `abs` are the exact functions. In the
   code each operation is rounded, see `reals.odin`. What `math.exp` and the others do is trusted, in `collections/core/math/math.1prover`.
   Checked with 40 000 samples of each: the real errors are at most half of what is trusted, except for `sqrt`, which is exactly rounded.
2. **Products.** `x * y` is where Z3 needed 18 to 40 s without an end. The strategy `Products` multiplies the inequalities that fit together and leaves
   Z3 something linear. It is 0.2 to 0.4 s now.
3. **An index in a product.** The error of a sum is `(n - 1) * eps * size`. With `n - 1` as the unknown number the products are half as long, and Z3's
   part of `slse` went from 530 to 230 ms.
4. **|x| made too many cases.** `|x| = x or |x| = -x` is only used where |x| could be too large for the proof. Before that one in ten runs took 10 s, now none of 14 does.
5. **Facts that Why3 has as lemmas with induction** are found: a recursive sum of what isn't negative isn't negative, and `abs(sum) <= size` if each part is.
6. **Rounding errors of a nested expression** like `-(d * d) / 2` with `d = x + rho - y` are added up automatically. In Why3 that is a chain of lemmas.
7. **A formula with a variable of a `forall` outside of it.** That was an old mistake in the simplifier for overflows. Z3 refused the formula, so nothing
   wrong was proved, but the attempt was lost.
8. **`-trace:smt` showed another formula than the one that was asked**, because Z3's abbreviations had the same names as some of 1prover's.
9. **Procedure groups** like `math.exp` where only some members have clauses.

## Still there

- One invariant had to be written, in `slse`. The length of `a` is there twice, as the number of terms and in each of the terms, and the guess replaces both.
- `len(a)` isn't known inside of a recursive pred, so `m` has to be given to `log_sum` and the others.
- For `exp(x)` and `exp(y)` with nearly the same x and y there are steps of a factor 32. So `GAUSS` is 1/2^39 and could be a bit smaller.
- Fused operations (`a * b + c` with only one rounding) and other rounding modes aren't modelled. Odin doesn't use them unless the code asks
  for it, with none of its four `-o:` options.
- All of the 40 changes that should break something are refused, for example `EPS`, `EXP` or `LOG2` half as large.
