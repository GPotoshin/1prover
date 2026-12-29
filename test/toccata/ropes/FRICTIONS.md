# What was in the way

## Recheck on 28 December 2026

All 14 declarations prove. The input predicate checks positive node lengths and valid leaf ranges. The queue proof bounds the total length by the Fibonacci capacity. Balancing now reads the older buckets first. Its formal postcondition covers length, while the native mixed-leaf test checks text order. See [the audit](../../STATUS.md) for individual verdicts.

## Earlier observations

[ropes](https://toccata.gitlabpages.inria.fr/toccata/gallery/ropes.en.html): a tree of string slices with concat, sub and the Fibonacci queue.
- The original stands on an axiomatic `char_string` (`app`, `sub`, extensionality) and proves its lemmas by induction over it; odin-prover has no axiomatic constants, so only lengths are stated. `NOT VERIFIED in fibonacci: a loop in a procedure without clauses isn't supported` is the helper that gives the code its Fibonacci numbers.
- `WRONG in concat: the return breaks 'ensures rope_len(result) == rope_len(r1) + rope_len(r2)'` and `WRONG in get: it stops in the statement that begins here, a pointer is nil`, `Bounds check failed: ... is out of range 0..<0`. The clause that makes these true is the original's `incount` (a leaf is a non-empty substring of its string, an application is two non-empty ropes), which needs `==>` over a sum type `Emp | Str | App`.
- What it needs: an inductive string/seq with concat and substring as terms, and a `pred` over a sum type that unfolds while a field is written.

## The sweep of 2026-12-28, and what `-try` found

`./odin-prover test/toccata/ropes -all -no-cache` gives 9 propositions: 3 proved, `insert` **not verified**, `balance` **not proved**, and 4 **wrong** (`get`, `concat`, `sub`, `insert_leaves`). `-try` prints the inputs:

- `insert` — **not verified**: `it calls 'fibonacci' on line 121, which has no clauses, so it is executed there`, which is the helper above: the original's Fibonacci numbers are a function, and a `pred` cannot call it.
- `get` — **wrong**: `it stops here, Bounds check failed: 1 is out of range 0..<1` with `r = &{text = "\xff", ofs = 1, count = 9223372036854775807, left = nil, right = nil}, i = 0`, and `a pointer is nil` with `r = &{text = "Aπ🦀", ofs = 0, count = 1, left = nil, right = &{...}}`.
- `concat` — **wrong**: `the return breaks 'ensures rope_len(result) == rope_len(r1) + rope_len(r2)'` with `r1.count = -1` and `r2.count = -9223372036854775808`, where `r1.count + r2.count` overflows.
- `sub` — **wrong**: `a pointer is nil` with `r = &{text = "", ofs = 0, count = 0, left = nil, right = &{...}}`, and `the call of sub breaks its 'requires ofs + new_len <= rope_len(r)'`.
- `insert_leaves` — **wrong**: `Bounds check failed: 6 is out of range 0..<6`, and its return breaks `ensures q_len(q, 2, len(q)) == q_len(old(q), 2, len(q)) + rope_len(r)`.

Each of those ropes has `count` of `-1`, of the largest `int`, or a leaf whose `ofs + count` runs past its `text`: all of them break `incount`, the invariant of the original, which is written above as a `pred` and is **not** in any `requires`. `incount` is what the proofs need and nothing asks for it; adding `requires incount(r)` to `get`/`sub`/`concat`/`insert_leaves`/`balance` is the change that makes the verdicts go away, and it is not made here because the clauses are the port and the frictions are the point.
