# What was in the way

Notes from porting [unraveling_a_card_trick](https://toccata.gitlabpages.inria.fr/toccata/gallery/unraveling_a_card_trick.en.html). 2 proved (`reverse`, `deck_of`), 2 not proved.

- **The theorem of the paper is an axiom in the original itself.** `GilbreathCardTrickPure` ends with `axiom gilbreath_card_trick` under a comment `(* TODO: prove it! *)`, so it is not a lemma here — `suit_ordered` and `suit_sorted` are stated, and `FRICTIONS.md` says so rather than dressing an unproven axiom as a goal.
- **An inductive relation has no direct form.** `inductive shuffle (a b c: list 'a)` with its four constructors became one pred that recurses on `c`, the merged deck, and takes the next card from `a` or from `b`. That is the same relation for the reachable cases.
- **`if any bool` is the scheduler's choice**, so the port takes from `a` whenever `a` still has a card: one legal interleaving of the original's nondeterminism.
- **Parameters can't be assigned**: ```NOT VERIFIED in shuffle_stacks: assigning to a parameter isn't supported```, so the two halves are walked through locals `pa`/`pb`. `shuffle_stacks  not proved` — ```maybe the return breaks 'ensures shuffle(rev(a, nil), rev(b, nil), result)' / there is a loop on line 60, and without an invariant the proof knows nothing about what it does```.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/unraveling_a_card_trick -all -no-cache -jobs:1 -budget:20000`

- `card_trick` — **not proved** — maybe the return breaks 'ensures length(result) == n * m'
- `shuffle_stacks` — **not proved** — maybe the return breaks 'ensures shuffle(rev(a, nil), rev(b, nil), result)'
