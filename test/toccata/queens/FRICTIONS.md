# What was in the way

Notes from porting [queens](https://toccata.gitlabpages.inria.fr/toccata/gallery/queens.en.html): in how many ways can n queens stand on a board such that none attacks another one? 5 proved in 4 s, with two invariants, one `use` and one `assert`. 18 of 18 planted mistakes are noticed.

- **`for c in free - left - right` wasn't supported.** Now a loop goes over a `bit_set`, of numbers or of an enum.
- **32 bits of a set were written out,** each with an `exists`, and that took minutes. `c in set` is now a function of its own, which knows what `+ - & | ~ <<` do.
- **`exists j :: at[j] + (k - j) == c`** has no term to look at. Now the numbers of the program are tried for j: 45 s became 0.06 s.
- **It was a matter of luck, and 9 to 23 s:** after `at[k] = c` Z3 looks at an old element for each new one, but not the other way round. odin-prover says that now. And if the guessed invariants don't help at once, what is
  written down is tried with more time first. All of ten seeds prove it now.

## Search with a 5,000 ms budget on 28 December

The recursive call in `fill` requires a quantified equivalence between the
bits in `left` and the diagonals attacked by earlier queens. The search did
not re-establish that correspondence for the next row.
