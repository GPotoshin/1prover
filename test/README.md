# The tests

Everything in here is a program that runs in Odin and has clauses. `make verdicts` proves all of it and writes [STATUS.md](STATUS.md). `make checks` is about 1prover itself, see [checks](../checks/run.py).

| Folder | |
|---|---|
| [toccata](toccata/README.md) | the Why3 gallery |
| [logicgallery](logicgallery/README.md) | formulas, normal forms and Horn clauses |
| [boldo](boldo/README.md) | Sylvie Boldo's programs with floats |
| [why3](why3) | sorts on arrays and lists |
| [advent](advent/FRICTIONS.md) | Advent of Code 2015 |
| [primitive_recursion](primitive_recursion) | an exercise sheet about primitive recursive functions |
| [collections](collections/README.md), [self_formalisation](self_formalisation/README.md) | small copies of procedures of `core:` and of 1prover |
| [prover](prover), [quantum_game](quantum_game) | a prover for first-order logic, and a game from a workshop |
| `reals`, `places`, `maps`, `dynamic_arrays`, `when`, `overview`, `control_flow`, `resolution`, `numbers`, `constants`, `lists`, `recursion`, `outside`, `together`, `old_in_requires` | one part of Odin or of 1prover each |
| `language` | the clauses themselves. [clauses.odin](language/clauses/clauses.odin) has all of them in one file |
| [wrong](wrong/FRICTIONS.md) | claims that are false. None of them may be proved |

What was in the way of a port is in the `FRICTIONS.md` next to it. These notes tell how it was when the port was made, so what couldn't be said then may work today. Only the part "Still open" is about
today: `test/verdicts.py --accept` writes it.
