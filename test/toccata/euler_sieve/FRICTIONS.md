# What was in the way

Notes from porting [euler_sieve](https://toccata.gitlabpages.inria.fr/toccata/gallery/euler_sieve.en.html): all primes up to a number, and every other number is crossed out only once. @RESULT@

- **A slow proof drowns in what it doesn't need.** The loop that collects the primes is a procedure of its own, and `collect` went from no proof after 293 s to 1.2 s.
- **`exists k :: m == n * k`** needs a number that Z3 can't guess. Now the factors of products that are there already are tried.
- **`forall i :: (a[i] < 0) == is_multiple(i, n)`** was used only where `is_multiple(i, n)` stands, and not where `a[i]` is. Now both count.
- **`a[a[i]]`** gives another one to look at each time, without an end. Two lemmas keep that away from the rest.
- It is still the slowest port: `cross_out` is most of it. There are 25 theorems, and that is too many clauses for what it does.
- **`last` below 3 is not covered.** `euler_sieve` has no clause of its own and its `collect` needs `2 <= len(a)`: with `last = 1` the answer is
  `[2]`, and with `last = 0` it stops at `a[0] = 2` with a bounds check. [examples.odin](examples.odin) stays at 10, 30 and 100.

## Search with a 5,000 ms budget on 28 December

The lemma `between` remained open. The proof of `one_more_prime` needs it
before it can extend the range of primes already accounted for.
