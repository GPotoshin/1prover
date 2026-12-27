# What was in the way

Notes from porting [equality_up_to_spaces](https://toccata.gitlabpages.inria.fr/toccata/gallery/equality_up_to_spaces.en.html): are two strings the same without the spaces? @RESULT@

- **A pred about `s[1:]`** got no induction. Now a part of a string or slice counts as something smaller.
- **Two facts about strings that are put together were missing:** equal ones have equal beginnings and ends, and a part with one letter depends on nothing but this letter.
- The original has 3 invariants and 4 asserts, here there are none.
