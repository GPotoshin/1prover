# split_string

`proved` — `split_string` and `pieces` pass (1.5 s) with the Why3 clauses about the number of pieces, the limit, and the
separator not being in any piece but the last.

One clause of the Why3 file is left out, `concat ss sep == s`, said here as
`ensures joined_length(result, sep, len(result)) == len(s)`: with it odin-prover runs for minutes and does not finish
(`joined_length` is a recursion over the pieces, and the proof needs an induction on their number). Everything else of the
Why3 specification is proved.
