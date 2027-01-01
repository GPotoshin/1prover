# knuth_prime_numbers

[knuth_prime_numbers](https://toccata.gitlabpages.inria.fr/toccata/gallery/knuth_prime_numbers.en.html). The first n primes, with the algorithm of Knuth.

## Still open

- `bertrand_postulate` is not proved: maybe what it says isn't always true
- `test` is not proved: search budget exhausted
- `prime_numbers` is not proved: search budget exhausted

## What was in the way

- `bertrand_postulate` is an axiom in the original: between a prime and its double there is another one. Here it is a lemma that isn't proved, so it stays visible as something open. An `axiom` would be supposed without a word.
- `test` goes on with `n + 2` and needs that there was a prime before. `prime_numbers` needs that nothing between two primes of the table is one, also after the next one was written.
