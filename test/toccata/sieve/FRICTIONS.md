# sieve

[sieve](https://toccata.gitlabpages.inria.fr/toccata/gallery/sieve.en.html). Every number begins with a mark, and each prime takes the marks of its multiples away, from `i * i` on.

## Still open

- `sieve` is not proved: maybe 'invariant forall j in 2..<i :: t[j] ==> is_prime(j)' isn't kept by an iteration

## What was in the way

- What is missing is that a number without a mark has a factor, and that the rounds before have reached every multiple below `i * i`. The original says both as asserts about `k * l`.
- `no_factor_lt` as an invariant took three minutes of work and proved nothing, so it's only defined here. [euler_sieve](../euler_sieve/FRICTIONS.md) has a sieve whose lemmas are proved.
