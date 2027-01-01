# WP_revisited

[WP_revisited](https://toccata.gitlabpages.inria.fr/toccata/gallery/WP_revisited.en.html). The weakest precondition for a small imperative language, with substitution and fresh variables.

## What was in the way

- `wp_is_sound` is trusted. In Why3 its proof stands on three axioms about `abstract_effects`. Nothing else here depends on it.
- The preds for the meaning use `map[string]int`. When the port was made that wasn't possible in a clause, so most of what is proved is about the formulas and not about their meaning. Keys of any type work since 31 December 2026, so this could be done now.
