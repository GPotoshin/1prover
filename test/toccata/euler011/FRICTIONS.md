# Proof obligations for euler011

## Search with a 5,000 ms budget on 28 December

In `find_max`, the call of `left_diag_c` still needs `i < rows`. The
remaining obligation is a bound at that call site.
