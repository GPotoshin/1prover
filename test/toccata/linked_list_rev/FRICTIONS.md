# Recheck on 29 December 2026

Both procedures prove. The previous append contract failed to constrain the second list. Joining a chain to itself can create a cycle. The caller now supplies a finite enumeration of distinct locations with a cut between the chains. Append proves their order and the single-link frame. Reversal proves every reversed link and preserves all unrelated cells.

# What was in the way

Notes from porting [linked_list_rev](https://toccata.gitlabpages.inria.fr/toccata/gallery/linked_list_rev.en.html). The code of `app` and `in_place_reverse` is the original's; what is missing is its ghost list of locations.

- odin-prover says `NOT PROVED in app: maybe the return breaks 'ensures segment(next, result)'` and `NOT PROVED in in_place_reverse: maybe 'invariant segment(next, r)' isn't kept by an iteration`, both with `it couldn't be tried: the pred 'segment' has no body`.
- `segment` is the walk "from p the next pointers end at null". It has no `decreases` to give — `next[p]` is any location, so the walk is not on a smaller parameter, it is the absence of a cycle — and a recursive pred without one stays uninterpreted, so nothing about it is unfolded.
- What the original proves is `list_seg result next (reverse lM) null`, with lM a ghost list of locations and four lemmas about list_seg. odin-prover has no notation for a ghost list of locations, so the reversal relation cannot be stated, only that the segment still ends.
- Why3 says `upd next !p !r`; here that is `next[p] = r` on the array of next pointers, which is the map `loc -> loc` of the original written out.
