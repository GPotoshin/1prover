# What was in the way

## Recheck on 28 December 2026

12 of 18 declarations prove. A nil tail can accept a block of any level, and the result of `push` takes its level from the block. Pairing requires equally deep children. At higher levels, `lookup` describes the returned block by its leaves. Only leaves have a meaningful value field. The higher-order update requires the total leaf count to fit its machine index. See the current report for the six open proofs. See [the audit](../../STATUS.md) for individual verdicts.

## Earlier observations

Notes from porting [random_access_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/random_access_list.en.html): a list indexed in binary, where a level holds pairs of the level below. @RESULT@

- The obstacle is the type. Why3's `ral 'a = Empty | Zero (ral ('a,'a)) | One 'a (ral ('a,'a))` changes its own parameter as it goes down, and a level holds values of twice the width. Here the level is a field of the node and a block is a complete binary tree of the values, so `shaped` says what the type used to say — and the level of the empty list has no place to live: `:169: WRONG in push: the call of push breaks its 'requires block_depth(block) == lev(l)'` with `l = &{level = 0, kind = .One, block = &{...}, rest = nil}`, because `lev(nil)` is 0 where the tail of a `.One` is really one level down. 5 of 17 proved (leaf, pair, the size and depth helpers), and most of the rest needs that level: `:156: NOT PROVED in size: ... 'ensures len(content(l)) == result * two(lev(l))'`, `:215: NOT PROVED in tail: ... 'ensures content(result) == list_rest(content(l), two(lev(l)))'`.
- Two recursions are refused before any proof: `:256: NOT PROVED in leaves: maybe the call of leaves makes nothing smaller` and `:270: NOT PROVED in change_at: maybe the call of change_at makes nothing smaller` — they go down two levels at once, so the `decreases` needs the depth of the tail, which is again the level that `nil` cannot say.
- It would need a way to write a type parameter that changes with the recursion (or a ghost level on every node including the empty one), and about 950 s per 1000 lines of proof work.

## Counterexample to the recursive precondition

In `push`, let the new block and the existing block each be a leaf, with
a level-zero `.One` node and a nil tail. Pairing the leaves creates a block
of depth one. The recursive call requires that depth to equal `lev(nil)`,
which is zero. This is a failure of the internal call contract.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/random_access_list -all -no-cache -jobs:1 -budget:20000`

- `change_at` — **not proved** — maybe the call of change_at makes nothing smaller
- `cons` — **not proved** — maybe the call of push breaks its 'requires sized(l) * two(lev(l)) <= max(int)'
- `fupdate` — **not proved** — maybe the return breaks 'ensures forall j: Zahl :: 0 <= j && j < len(content(l)) && j != i ==> content(result)[j] == content(l)[j]'
- `going_down` — **not proved** — maybe the call of change_at breaks its 'requires 0 <= at'
- `leaves` — **not proved** — maybe the call of leaves makes nothing smaller
- `lookup` — **not proved** — maybe the return breaks 'ensures result.value == list_element(content(l), i * two(lev(l)))'
- `push` — **not proved** — the call of push breaks its 'requires block_depth(block) == lev(l)'
- `size` — **not proved** — maybe the return breaks 'ensures len(content(l)) == result * two(lev(l))'
- `tail` — **not proved** — the call of one breaks its 'requires rest == nil || 0 < rest.level'; maybe the return breaks 'ensures content(result) == list_rest(content(l), two(lev(l)))'; maybe the return breaks 'ensures shaped(result)'
- `update` — **not proved** — proof search reached the 20000 ms work budget; the return breaks 'ensures content(result) == put_all(content(l), i * two(lev(l)), flattened(y, nil))'; the return breaks 'ensures lev(result) == lev(l)'; the return breaks 'ensures shaped(result)'
- `update_value` — **not proved** — maybe the call of update breaks its 'requires i < sized(l)'
- `value_at` — **not proved** — maybe the call of lookup breaks its 'requires i < sized(l)'
