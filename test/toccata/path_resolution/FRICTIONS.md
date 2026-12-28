# Proof obligations for path_resolution

## Search with a 5,000 ms budget on 28 December

The first unresolved lemma in this chain is `in_two_parts`. The proof of
`posix_is_right` uses that split. The dependency then reaches `resolve_from`
and finally `resolve`.
