# What was in the way

Notes from porting [WP_revisited](https://toccata.gitlabpages.inria.fr/toccata/gallery/WP_revisited.en.html): a
weakest-precondition calculus for a small imperative language, with the language, `msubst`, `fresh_from`,
`abstract_effects` and `wp`.

- Proved: `msubst` (8.9 s), `msubst_term` (2.4 s), `abstract_effects` (1.5 s), `wp` (6.7 s) and `fresh_from`, so the
  calculus itself is checked against its own postconditions (`result != nil` on every constructor).
- `trusted`: `wp_is_sound`, the source's `valid_wp` and `monotonicity`. Its Why3 proof rests on three axioms about
  `abstract_effects` (`abstract_effects_specialize`, `abstract_effects_distrib_conj`, `abstract_effects_monotonic`), and
  odin-prover has no axiomatic constants, so the statement is an assumption here. It is marked `trusted` in the port, and
  nothing else depends on it.
- `expected 'int', got 'string'`, three times, for the `eval_int` and `eval_fmla` preds: they take
  `sigma: map[string]int`, and a clause of odin-prover cannot hold a map from strings ("expected 'int', got 'string'"). The
  semantics of the source is therefore written only as far as it parses: the preds are there, but not usable in a proof.
  `odin`'s own evaluator in `examples.odin` checks the same relation at run time and is what the assertions use.
- What would lift it: a map whose keys are strings in a clause, and a way to say `forall w. f` over a *list* of written
  variables, which is what `abstract_effects` is in the source.
