# Small pieces of 1prover

| Folder | What it says |
|---|---|
| [leave_out_int](leave_out_int/leave_out_int.odin) | how 1prover chooses which tests to leave out: an array that grows with `append`, shrinks with `pop`, and a part of it that is returned |
| [word_operations](word_operations/words.odin) | conversions of words, shifts, checked products, remainders and comparisons |

The false claims about the same operations are in [wrong/word_operations](../wrong/word_operations/words.odin). The contracts of the real source are in
[1prover_formalisation](../../1prover_formalisation/FRICTIONS.md).
