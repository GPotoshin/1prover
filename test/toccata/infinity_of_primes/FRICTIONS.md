# What was in the way

Notes from porting [infinity_of_primes](https://toccata.gitlabpages.inria.fr/toccata/gallery/infinity_of_primes.en.html): a prime factor of n, and n primes one after the other. `prime_factor` is proved; the other one is not.

- odin-prover says `NOT PROVED in infinity_of_primes: maybe 'invariant x >= 1' isn't kept by an iteration`, and `it is proved if this doesn't overflow: 'x + 1' on line 46, 'x + 1' on line 47, 'x * (x + 1)' on line 47`; also `maybe the call of prime_factor breaks its 'requires n <= 1_000_000_000'`.
- What it needs: a bound on x, which Why3 does not have to give because its int is unbounded. x doubles in size every round (x * (x+1)), so the only honest bound is a small n, and the contract already says n <= 6.
- The set of the original (`fset int`, `cardinal s = n`, `add p s`) is an array of the n primes here: what the proof uses from the set is that the primes come out one per round, and that is `s[i] = p`.
