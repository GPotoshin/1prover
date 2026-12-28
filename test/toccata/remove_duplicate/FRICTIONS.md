# Duplicate removal

The open postcondition for `remove_duplicate` concerns the unused suffix.
Every position from the returned length to the end of the array must equal
its original value. A proof about the compacted prefix leaves this separate
obligation about writes outside the prefix.
