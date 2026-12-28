# Proof obligations for verifythis_2015_relaxed_prefix

## Search with a 5,000 ms budget on 28 December

When `shift == 1`, `is_relaxed_prefix` must preserve the equality of the
parts on either side of `ignored`. This is the branch where one element
has already been skipped.
