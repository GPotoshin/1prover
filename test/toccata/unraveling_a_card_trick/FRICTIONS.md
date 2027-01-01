# unraveling_a_card_trick

[unraveling_a_card_trick](https://toccata.gitlabpages.inria.fr/toccata/gallery/unraveling_a_card_trick.en.html). Gilbreath's card trick.

## What was in the way

- **The theorem itself is an axiom in the original** (`TODO: prove it!`), so it isn't a claim here. What is proved is that the result is a shuffle of the two piles, and its length.
- `shuffle` has four rules in Why3. Here it is a pred that takes the next card from one of the two piles.
- Which pile the next card comes from is open in the original. The port takes one legal order.
