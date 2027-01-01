# decrease1

[decrease1](https://toccata.gitlabpages.inria.fr/toccata/gallery/decrease1.en.html). The values never fall by more than one from one element to the next, so the search for the first zero can jump.

## What was in the way

- **The values have a limit here**, `a[k] <= max(int) - len(a)`. Without it `i + a[i]` wraps around for `{1, max(int)}`, and the next read stops the program.
- The pred and the lemma calculate with `Zahl`, because `a[i] - 1` would wrap for `min(int)`.
- The original has 2 invariants and 2 variants. None of them is needed.
