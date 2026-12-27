# What was in the way

Notes from porting [string_hex_encoding](https://toccata.gitlabpages.inria.fr/toccata/gallery/string_hex_encoding.en.html): bytes to hexadecimal digits and back. @RESULT@

- **A pred with several parts wasn't taken apart.** `is_encoding(s, t)` says something about the length and something about every element. As an invariant only the second part is true up to `i`. Now every part is its own guess.
- **`t` is twice as long as `s`.** Guesses went up to `i` in both. Now `len(t) == 2 * len(s)` makes it `2 * i` in `t`. It wasn't proved in 16 s before, and takes 0.2 s now without an invariant.
- **Nothing looks at the text that comes in.** `decode` takes `len(t) / 2` bytes and `value` takes any byte, so an odd length or a letter that
  isn't a digit gives a wrong answer without a word (`decode("F")` is `""`); the `is_valid(t)` of the clause is all there is.
