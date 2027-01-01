# string_search

[string_search](https://toccata.gitlabpages.inria.fr/toccata/gallery/string_search.en.html). Searching a text with the table of bad shifts.

## What was in the way

- The two lemmas `shift` and `no_shift` of the original say that the table jumps over no occurrence. Here they are `mismatch` and `skipped`, about `matches(pat, text, j)` and not about parts of strings.
