# string_search

`not proved` — `search2`: `maybe 'invariant forall j in 0..<i :: !matches(pat, text, j)' isn't kept by an iteration`
(the Why3 version compares `substring text i m = pat`, which is `matches pat text i`, and odin-prover does not connect
`text[i:i+m] == pat` with the predicate); `search`: the same invariant, and `it couldn't be tried: none of 14426 inputs
satisfies the requires`. `occurs`, `search1` and `make_table` are proved. 140 s.

What it needs: the two lemmas `shift` and `no_shift` of the Why3 file, which say that the bad shift table jumps over no
occurrence. They are ghost lemmas about `substring` and the map, so the port has nothing to state them with; the table is
a `[256]int` whose invariant is in the `requires` of `search`.
