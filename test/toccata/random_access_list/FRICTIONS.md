# random_access_list

[random_access_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/random_access_list.en.html). A list with binary indices, where a level holds pairs of the level below.

## Still open

- `lookup` is not proved: maybe the return breaks 'ensures block_length(result) == two(lev(l))'
- `value_at` is not proved: maybe the call of lookup breaks its 'requires i < sized(l)'
- `tail` is not proved: search budget exhausted
- `update` is not proved: search budget exhausted
- `update_value` is not proved: maybe the return breaks 'ensures content(result) == replaced_values(content(l), i, value)'
- `fupdate` is not proved: maybe the return breaks 'ensures len(content(result)) == len(content(l))'

## What was in the way

- **The type is the obstacle.** In Why3 it changes its own parameter on the way down: `Zero (ral ('a, 'a))`. Here the level is a field of the node and a block is a complete binary tree, so the pred `shaped` says what the type says there.
- An empty list can take a block of any level, so the level of a result comes from the block and not from the list. The first contract had that wrong, and a counterexample with two leaves showed it.
- For the levels above, `lookup` is described with the leaves of the block. Only a leaf has a value.
