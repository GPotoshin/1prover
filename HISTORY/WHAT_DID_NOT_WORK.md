# What didn't work

Some of it was only slow, some of it proved things that are false. The mistake behind most of them: something that was right in one place was used everywhere.

## False proofs, and what was behind them

- **Two inductions in one proof.** "True for a smaller `i` and any `j`" and "true for a smaller `j` and any `i`" proved each other in a circle. A lemma has one induction for all of its checks.
- **Quantifiers in recursive functions of Z3 5.1**: one call was proved to be 1 and 2. They are functions of their own now.
- **A lemma for the wrong numbers.** `x + x > x` is true for `Zahl` and false for an `int` that wraps. `x == x` is right for every number and wrong for a NaN, and with the bits it was a fact about one. `x*x != 2` is
  right for every `f64` and wrong for a real number. A fact belongs to the model in which it was proved.
- **Intervals that are too narrow** are as bad as a false axiom, because "this can't overflow" follows from them. And a typed constant that loses its type: with `X: u8 : 200`, `x += 100` gives 44.
- **Names replaced by their spelling.** The value of a local variable was put wherever its name stood, also behind a `forall` with the same name. So `forall x: int :: x == 0` was proved after `x := 0`.
- **A search with a limit where the answer has to be complete.** "Does this procedure change its parameter?" looked five calls deep and then said no. The next version said yes at the limit, every recursion
  seemed to change everything, and 196 proofs were gone. Such a question needs a set of what was already seen.
- **A pred and a procedure with one name.** The clause meant one of them and the reader the other. That is refused now.
- **Checks that believe that two parts agree.** `result == a + b` was exact in one place and wrapped in another, depending on which side was read first. Now it is one more small goal that both are the same.

## Proofs

- **The counting sort as one proof.** The recursive count, both loops and the permutation together took 91 to 120 seconds and always missed one equality. More `use`, explicit premises and a limit `k <= 4` didn't
  help. Smaller procedures did.
- **Clauses that say the same aren't equally good.** `0..<v`, `v` and `v+1..<k` as three clauses weren't kept by the loop, one clause over `0..<k` with an `if` was.
- **Taking out everything that a hint calls unnecessary.** Without the invariant of `count_into` it was still proved, and took 223 ms instead of 31.
- **A proof without `-disable:lemmas` isn't worse.** That mode is there to find false lemmas in `test/wrong`. True theorems may need the others.
- **A concrete trace instead of a theorem.** `[0, 1, 0]` was sorted and proved in 42 ms, and that says something about `[0, 1, 0]`.
- **More time.** It makes "not proved" out of "not proved", later. LeetCode 26 once used 198 seconds without an answer, so there has to be a limit for the work.

## Code

- **Copies of maps and arrays.** `b := a` copies the head of a map and shares its slots, and when one of them grows, the other reads what was freed. That was the panic in `dynamic_map_internal.odin` which had looked
  like a race for weeks, and later the reason why `try_ideas` lost facts. Whoever puts a struct back uses `own_storage`.
- **A rewriting for every construct.** `for &x in a`, `p := &a[i]` and `s := a[1:]` each replaced a name by the text that it stood for. Each was right for the cases it was written for, and crashed for the next one. One
  idea, a place that has several names, replaced them.
- **A copy of the source text.** `words_of_node` finds the words of a node by their address. In a copy it finds nothing, and a unit without any float went from 0.4 to 14 seconds.
- **One list for two meanings.** `theorem.found` has the lemmas that 1prover chose itself. With those of a `use forall` in it, `colis` began again and again, 50 seconds instead of 23.
- **Random values for a type that isn't the user's.** An exact number with a count of 9223372036854775807 stopped the support code, and the user read `WRONG`. What stops there says nothing about the program. And in
  `running/` all built-in names need `ff_builtin.`, because a user's own `max` hides the other one.

## Speed

All of these were measured and thrown away: structs without holes, `i32` for positions, `#packed`, arrays of fields, one table instead of four maps (all 0 %), one prepared solver for all attempts (2 % less work, some
proofs later), one Z3 context for each attempt (three proofs lost), Z3 without strings (12 proofs of `colis` lost).

## Working together

- Logs, messages and copies next to the source. After some days nobody knew which of them still told the truth. Experiments go to `playground/`, and the conclusion into a test or in here.
- A script with `perl -i` emptied ten notes that weren't in git. Commit before changing many files, or write them with something that can fail without losing them.
- A table of what isn't proved that is kept by hand is wrong a day later. `test/verdicts.py` writes it now.
