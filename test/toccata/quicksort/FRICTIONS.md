# Quicksort

The 5,000 ms search for `quick_rec3` left the return condition
`is_sorted(a, l, r)` unresolved. This blocks the wrapper `quicksort3`.
In the traditional variant, `quick_rec_traditional` still needed an
index bound for `a`. Its caller `quicksort_traditional` depends on that proof.
