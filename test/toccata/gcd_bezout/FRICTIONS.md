# What was in the way

Notes from porting [gcd_bezout](https://toccata.gitlabpages.inria.fr/toccata/gallery/gcd_bezout.en.html): Euclid with a loop that also finds `a` and `b` with `a * u + b * v == result`. @RESULT@

- **It took 2.3 s.** The products of the unknown `a` and `b` made it hard. With names for all products it is linear and takes 50 ms.
- **Only the number comes back.** `gcd` returns `result` alone. That `result` is a combination of `x` and `y` is in the clause (the
  `exists a, b`), but the two numbers aren't among the results as they are in Why3, so [examples.odin](examples.odin) puts the combination
  together by hand.
