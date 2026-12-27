# What was in the way

[ropes](https://toccata.gitlabpages.inria.fr/toccata/gallery/ropes.en.html): a tree of string slices with concat, sub and the Fibonacci queue.
- The original stands on an axiomatic `char_string` (`app`, `sub`, extensionality) and proves its lemmas by induction over it; odin-prover has no axiomatic constants, so only lengths are stated. `NOT VERIFIED in fibonacci: a loop in a procedure without clauses isn't supported` is the helper that gives the code its Fibonacci numbers.
- `WRONG in concat: the return breaks 'ensures rope_len(result) == rope_len(r1) + rope_len(r2)'` and `WRONG in get: it stops in the statement that begins here, a pointer is nil`, `Bounds check failed: ... is out of range 0..<0`. The clause that makes these true is the original's `incount` (a leaf is a non-empty substring of its string, an application is two non-empty ropes), which needs `==>` over a sum type `Emp | Str | App`.
- What it needs: an inductive string/seq with concat and substring as terms, and a `pred` over a sum type that unfolds while a field is written.
