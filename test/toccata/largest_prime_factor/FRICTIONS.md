# largest_prime_factor

[largest_prime_factor](https://toccata.gitlabpages.inria.fr/toccata/gallery/largest_prime_factor.en.html). The smallest divisor, and the largest prime factor with it.

## Still open

- `smallest_divisor` is not proved: maybe the call of smallest_divisor breaks its 'requires forall i in 2..<d :: !divides(i, n)'
- `largest_prime_factor` is not proved: search budget exhausted

## What was in the way

- `d * d` has to fit in an `int`, so the contract has `n <= 1_000_000_000`. That `d` stays below that in the loop isn't found.
- `largest_prime_factor` needs that a prime that divides a product divides one of the factors. The original has an assert about `coprime` for that.
