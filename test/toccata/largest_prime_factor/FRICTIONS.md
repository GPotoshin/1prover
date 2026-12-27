# What was in the way

Notes from porting [largest_prime_factor](https://toccata.gitlabpages.inria.fr/toccata/gallery/largest_prime_factor.en.html). Both procedures are **not proved**.

- **`smallest_divisor: it is proved if this doesn't overflow: 'd * d' on line 39 ... for that it is enough that the requires has d, n between -1000000000 and 1000000000`** — Odin's `int` is bounded and Why3's is not, so the test `d * d > n` needs a range that the current `requires 2 <= n && n <= 1000000000` still leaves open for `d`.
- **`largest_prime_factor: 'invariant forall i: Zahl :: divides(i, target) && i >= 2 ==> i >= factor && divides(i, n)' doesn't hold before the loop`** — it needs Why3's `assert { forall i. prime i /\ divides i n /\ i > d -> coprime d i && divides i !target }`, and `coprime` as a pred does not give the division lemma that step is.
