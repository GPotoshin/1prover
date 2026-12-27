# What was in the way

Notes from porting [disamb](https://toccata.gitlabpages.inria.fr/toccata/gallery/disamb.en.html): a grammar that can be read in two ways, and one that can't, have the same words. @RESULT@

- **`is_sum(e[:i]) && is_sum(e[i + 1:])`**: a pred about parts of a slice had no induction. Now it goes over the length.
- There are three short lemmas. In the original two of them need each other and have ghost arguments.
- **`joined` was proved only with some random numbers.** The `assert` says the one step that matters, and with it every seed works.

- **No `examples.odin`**: the port has nothing to call. `Token` is the only declaration outside the `/* @Verif */` block, which holds preds and lemmas only, so `odin run test/toccata/disamb` stops with `Undefined entry point procedure 'main'`.
