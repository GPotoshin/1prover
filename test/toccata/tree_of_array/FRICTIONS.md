# Proof obligations for tree_of_array

## Verification on 30 December 2026

3 of 3 declarations proved.

The size and height bounds for the two balanced children now combine in a separate arithmetic lemma. The traversal specification still covers the entire input segment.

## Earlier notes from the port

## Search with a 5,000 ms budget on 28 December

The subtree builder `tree_of_array_aux` must show that its traversal is
the original array segment starting at `lo`, expressed by
`inorder_is(result, a, lo)`. The public `tree_of_array` depends on this proof.
