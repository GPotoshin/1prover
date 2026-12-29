# Recheck on 29 December 2026

All four declarations prove. Two assertions relate each tail enumeration at index i to the original at i + 1. This separates the check on the first element from the recursive comparison and preserves the original equality contract.

# What was in the way

[same_fringe](https://toccata.gitlabpages.inria.fr/toccata/gallery/same_fringe.en.html): the same fringe, decided without building the lists.
- `spine` (the original's `enum`) and `leaf` are proved, with `ensures enum_length(result) == enum_length(e) + size(t)`.
- `NOT PROVED in eq_enum: maybe the return breaks 'ensures result == (enum_length(e1) == enum_length(e2) && forall i in 0..<enum_length(e1) :: nth_enum(e1, i) == nth_enum(e2, i))'`, and `same_fringe` follows it. The original gets there through `enum_elements result = elements t ++ enum_elements e`, a fact about `++` it proves by induction as the recursion unfolds.
- What it needs: `decreases`-guided unfolding of a `pred` at a known index (`nth_enum` is recursive in a numeric index; the `decreases` is accepted, the unfolding is not), or a `seq` for the element order.
