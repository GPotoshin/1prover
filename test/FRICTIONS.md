# Loose Odin examples

## Counterexamples from the 28 December sweep

- In `test.odin`, `max` promises that the larger value always equals the first argument. With `a = -1` and `b = 0`, the result is 0. The separate `max.odin` declares a different contract with the same procedure name. Both must appear in the report.
- In `two_sum.odin`, `twoSum` accepts `[min(int), min(int), 0]` and target 0 because the first two elements add to zero under machine wraparound. It returns `[0, 0]`, violating the distinct-index requirement. A mathematical two-pointer proof needs bounds on the sums used to order the search, or code that compares them in a wider type.
