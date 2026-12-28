# Advent of Code 2015, days 1 to 25: what was in the way

Every day is written from the rules, with small examples of its own in [main.odin](main.odin). `odin run test/advent` runs them,
`./odin-prover test/advent` proves them.

## What odin-prover learned here

| day | in the way | now |
| --- | --- | --- |
| 1, 8, 12 | loops over text need an invariant that is the clause for a part of it | it is guessed: "the same, up to i" |
| 3, 6, 18 | `y * SIZE + x` is hard for Z3 with an unknown factor | products of unknowns begin as unknown functions, and are only opened if there is no proof |
| 7 | shifts by an unknown number: 17 s and no proof | the same for shifts: 0.5 s |
| 9, 13 | a `requires` that was too weak only gave "unknown" | small worlds: the procedure is tried with short slices and small numbers, and a real example is shown |
| 11 | "unknown" for a loop whose number of rounds is known | such a loop is unrolled |
| 14 | an example that wasn't one | every example is checked again with its numbers |
| 15, 20 | nested loops needed 4 to 6 written invariants | "for what is done so far" is guessed for nested loops too |
| 18 | a struct was forgotten by a loop that changes one field | only this field is forgotten |
| 19 | lemmas couldn't talk about slices | they can |
| 20 | `house % elf == 0` with two unknowns | the same for `/` and `%`, together with their simple facts |
| 21 | `result == who_wins(a, b)`, and the loop changes a and b | "the answer stays the same" is guessed |
| 22 | seven fields and five spells: 32 s of work | preds without recursion that make a struct are closed at first: 1 s |

Two more came out while trying to break it: `a[i].x = 0`, `m[1][2] = 3` and `for &x in a` are understood now, and a wrong clause about a
fixed array is answered with an example after 2 s instead of 5 s, because the small world is asked while the long attempts still run.

Only day 10 has written loop invariants, and day 25 a `use`.

## What odin-prover can't see

Day 22 was proved and wrong. If the poison defeats the boss at the beginning of a round then the wizard has won, but the clause made them
cast one more spell, and so did the program. Both came from the same misunderstanding. An example in `main` found it. A proof
is only as good as its clauses, so it is worth it to run small examples as well.

## Still in the way

- `&c.a` outside of `for &x in a`, `b := a` for a local slice, and loops over the runes of a string aren't supported.
- Day 9, 11, 13 and 15 need most of the time.

## Search with a 5,000 ms budget on 28 December

The searches for `shortest_way` and `best_seating` left the feasibility predicates
`is_way` and `is_seating` open at return. For `cookie` the missing equality
relates the computed result to `score(all, a, b, c)`. The caller `best_cookie`
depends on that equality.

The release sweep also exhausted the search budget on three quantified
postconditions. In `deliver`, each entry must equal the house reached after
that many moves. In `live`, each cell in the new grid must follow the neighbor
rule on the original grid. In `bring_presents`, every house’s total must
match the specification `presents(h, len(houses) - 1)`.
