# What was in the way

Notes from porting [toy_compiler](https://toccata.gitlabpages.inria.fr/toccata/gallery/toy_compiler.en.html). 3 proved (`compile_to`, `compile_code`, `evaluate`), 3 not proved.

- **No variant type.** `type expr = Cte int | Plus expr expr | ...` became a tag `op: int` with the fields only that tag uses, and the same clauses read `e.op == 0`. The tag range `0 <= e.op && e.op <= 3` is the type's invariant and has to be in `is_expr` — without it `evaluate` came back `WRONG ... with e = &{op = 4, ...}, it returns 0`.
- **`compile e ++ r` is `compile(e, r)`.** odin-prover builds no list append, so the code that follows an expression is an argument: `compile :: pred(e, r) -> ^Asm`. The original's lemma then reads `compute(s, compile(e, r)) == compute(cons_stack(eval_expr(e), s), r)`, and it is the open goal: ```NOT PROVED in soundness_gen: maybe what it says isn't always true / 3568 runs of the code don't break it```.
- **The two recursive predicates `compile` and `compute` do not unfold into each other**, which is what the soundness proof is: `soundness  not proved`, ```run: maybe the invariant compute(s, a) == compute(nil, compile(e, nil)) isn't kept by an iteration```. In Why3 this is `soundness_gen` by induction on `e` with `variant { e }`.
