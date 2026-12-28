# What was in the way

## 27 December 2026 · Evening check

27 proved and 1 trusted. `run` is conditional on termination. The exploration proofs depend
on the trusted `is_possible` contract and assume that the `ensure` in `assigned` does not stop
execution. See the [uncached timings](../../../HISTORY/KERNEL-2026-12-27.md).

## Porting history

Notes from porting the symbolic interpreter, and what became of them. The first version was written with odin-prover as it
was (apart from points 1, 2 and 3, without which it couldn't go on), the second one after the improvements.

|                                   | first version         | now    |
|-----------------------------------|-----------------------|--------|
| lines of clauses                  | 269                   | 217    |
| asserts                           | 33                    | 6      |
| uses of lemmas                    | 23                    | 19     |
| preds that copy a procedure       | 5                     | 0      |
| trusted procedures                | 2                     | 1      |
| proving the whole file            | 50 s, and it failed   | 2 s    |

## Solved in odin-prover

1. **A pred could only have one thing after `decreases`.** The meaning of a loop goes by the program first and then by the
   iterations that are left. Now it can be `decreases c, 0, left`, with numbers and pointers, as for procedures.
2. **It could hang for ever without a word.** The search for an example ignores its time limit if there are recursive preds
   and a `forall`. It isn't started then anymore. Later it turned out that unfolding recursive preds without an end can do the
   same, but only now and then. So that runs in a process of its own, which is ended when its time is over.
3. **One slow procedure held up everything.** `-only:name` proves only that one, and proofs run at the same time now.
4. **A proof depended on the ones before it.** Every proof got all preds that had been used so far, so `explore_loop` was
   proved alone but not in the whole file. Now each one runs in its own process and only knows what it needs.
5. **When it was interrupted everything was lost.** What is proved is saved while the rest is still running.
6. **Clauses copied the code.** A number in a struct could be anything in a clause, also one that doesn't fit in an `int`. So
   procedures that read structs were of no use there, and the evaluator was written twice, once more as preds, with
   two more preds only for the size of an `int`. Now a number from a struct, an array or a map is always an `int`, and
   `evaluate()` itself is the meaning of an expression.
7. **Asserts copied the code.** After `x := new_clone(Constraint{...})` there were asserts for what `solves` and the others say
   about just that node. A pred is unfolded as often as it takes now for nodes that the code writes out, for `nil`,
   and for pointers that the code compares with `nil`. (A pred that can stay at the same pointer is left out.)
8. **Asserts only told Z3 a number.** For `exists n` it tries 0, 1 and the numbers that another `exists` provides by itself.
9. **Nobody knows which asserts are still needed.** `-hints` tries every one and names the needless ones. In the older ports
   there were 39.
10. **The same expression three times.** `first := execute(...)` in a pred or a lemma gives it a name.
11. **Long chains of `x if kind == .A else y if ...`.** There is a `switch` for that. It complains about a missing case.
12. **A limit that is only checked when it runs needed a trusted procedure.** `ensure(n < max(int))` is known to be true after
    it, and the result says `if no ensure stops it`. `min(int)` and `max(int)` can be used in clauses too.
13. **It waited 5 s for the wrong strategy.** All of them get a short time first, and only then a long one. And `a && b` is
    proved in parts.
14. **"Provided that it terminates" where it is obvious.** If a procedure only calls itself with a field of a pointer it doesn't
    need a `decreases`.
15. **Declared types of a pred's parameters were ignored** if the pred wasn't recursive.
16. **One mistake, eight messages.** Only the first one is printed.

## Solved in the port

- Four procedures had the same three long `ensures`, for one state or a list and for a command or the rest of a loop.
  Now these are the preds `is_right` and `is_right_for_all`.
- A pred with an `if` between lists, right in a `forall`, is hard for Z3 to find. It got a name and is `@(opaque)`
  (`yields`). That made the difference between a timeout and 30 ms.
- The proof found a mistake in the first version of `execute`: with a limit of 0 it said `.Unbound` instead of `.Loop_Limit`.

## Still there

- Whether a pred should be `@(opaque)`, as above, has to be found out by trying. odin-prover could notice it.
- Lemmas can't use each other. An induction over two things, like `more_iterations` and `higher_limit`, needs two lemmas and
  a `requires forall` that connects them.
- `among(list.state, list)` has to be asserted, or the first state isn't seen as a part of the list.
- For Z3 there still are structs with impossible numbers, they are only read as if they were possible. So two structs with
  the same fields aren't known to be equal in a lemma. In procedures they are, for what the code has read.
- The result of a pred `-> int` has no limits. For that it should be `-> Zahl`, and `int` should mean an `int`.
- A file only knows its own procedures, so `is_possible` has to be there to call the one in solver.odin.
- One check in test/why3/isort2.odin takes 5 s, because the facts about `is_permutation` are only tried after everything else.

## Different from the original

- States have no ghost fields for the values of the symbolic variables. Everything is said for all values instead.
- The meaning of programs is a function instead of a relation, so that it is deterministic and total needs no proof.
- Symbolic variables are numbers that are counted up, and the constraint solver is Z3 with 64-bit numbers. That the solver is
  right when it says "no solution" is trusted, as in the original.
- Numbers are ints that wrap around, in both interpreters.
- `run()` is only proved for the case that it comes to an end, as in the original.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/symbolic -all -no-cache -jobs:1 -budget:20000`

- `explore` — **not proved** — maybe the return breaks 'ensures is_right(result, s, limit, limit, false, c)'
- `explore_all` — **not proved** — it relies on explore, and that isn't proved
- `explore_loop` — **not proved** — maybe the return breaks 'ensures is_right(result, s, limit, left, true, c)'
- `explore_loop_all` — **not proved** — it relies on explore_loop, and that isn't proved
