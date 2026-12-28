# Skew heaps

The search for `heapsort` reached the 5,000 ms limit while checking the
multiplicity invariant. After each insertion, `count(t, y)` must agree
with `count_equal(a, y, 0, i)` for every integer, including repeated keys.
