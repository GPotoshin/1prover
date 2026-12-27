# What was in the way

Notes from porting [binary_sqrt](https://toccata.gitlabpages.inria.fr/toccata/gallery/binary_sqrt.en.html). 2 proved in 0.8 s. The procedure has no assert, and that it ends is found.

- **The original calculates with real numbers.** Odin has none, and with `f64` every doubling of `eps` adds a rounding error to what can be said at the end. So the procedure is about
  `int`s, which are fixed-point numbers if one likes, and it's proved that nothing overflows. The theorem about real numbers is there too, as a lemma.
- **`let low = ... in ...`** isn't the syntax, it is `low := ...` in a line of its own. The message only said "expected '}', got 'low'".
- **`use root_is_near(r, 2 * eps, n - 1)`** wasn't enough, an assert with what it says was. Z3 has to find the requires and the products at the same time then.
