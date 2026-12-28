# VACID-0 binary heaps

The heap uses a dynamic array and expresses element multiplicity through
`count_equal`. Insertion and extraction must preserve both parent ordering
and those counts before heap sort can use them. All five propositions
proved in the 5,000 ms and 20,000 ms searches on 28 December. Earlier
timeouts give no counterexample to the heap contracts.

The repeated 5,000 ms release sweep reached its budget checking that
`extract_min` restores `is_heap(h)`. This left `heap_sort` and its caller
`test_harness` without a verified dependency. The earlier success and this
inconclusive run show why the budget and the individual results matter.
