# infinity_of_primes

[infinity_of_primes](https://toccata.gitlabpages.inria.fr/toccata/gallery/infinity_of_primes.en.html). A prime factor of n, and n primes one after the other.

## Still open

- `infinity_of_primes` is not proved: maybe 'invariant x >= 1' isn't kept by an iteration

## What was in the way

- `prime_factor` is proved. For the other one `x` is multiplied by `x + 1` in every round, so it doubles its digits. In Why3 numbers have no limit, and here even `n <= 6` in the contract isn't enough to find a limit for `x` in each round.
- The set of the original is an array of the n primes: `s[i]` is the one of round i.
