# Proof obligations for tree_of_array

## Search with a 5,000 ms budget on 28 December

The subtree builder `tree_of_array_aux` must show that its traversal is
the original array segment starting at `lo`, expressed by
`inorder_is(result, a, lo)`. The public `tree_of_array` depends on this proof.
