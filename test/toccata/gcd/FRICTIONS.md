# What was in the way

Notes from porting [gcd](https://toccata.gitlabpages.inria.fr/toccata/gallery/gcd.en.html): the greatest common divisor by Euclid, once with a recursion and once with a loop, and only with halves. @RESULT@

- **Which `k`?** `divides(d, n)` is `exists k :: n == d * k`, and Z3 is bad at finding a `k` that is a product. Every step needed an `assert` with the right one. Now odin-prover calculates it: what is known are equations, the products in them are the unknowns, and a combination of the equations that gives the wanted one gives `k` too. No clause is left.
- **The loop needed an invariant with `exists`.** Now "whatever is right for the rest is right for all of it" is a guess for every loop that ends with a return: `forall result :: is_gcd(result, u, v) ==> is_gcd(result, old u, old v)`. That is what the recursive one proves by itself, and it is enough here.
- **`gcd(b, a % b)` needed a `decreases`.** A remainder is now one of the guesses. The one with halves still says `decreases v, u`, because the first call only swaps the two.
- **Runs say nothing about `exists k: Zahl`.** They can't try all of them, so wrong guesses were only found out by Z3. That is still so.
