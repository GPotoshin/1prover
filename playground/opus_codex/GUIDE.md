# odin-prover for somebody who is new here

Written by Opus on 26 December 2026. Every source file begins with a comment about its idea, so this only says in which order to read them, what
they can't tell you, and what has already gone wrong.

## What counts, in this order

1. **Nothing false is ever proved.** One wrong fact proves everything, so this comes before all of the rest.
2. **Few clauses.** Best is none besides `requires` and `ensures`. Whoever has to write an invariant has found a friction.
3. **Speed.** The goal is one second for 1000 lines of Odin. A first proof of `test/` takes ten times as long today, the second one is below that.
4. **Messages that are true.** `WRONG` is only said with an input that broke a run of the real code. Everything else is `NOT PROVED`.
5. **Little code.** No special cases: a rule that only helps one example isn't wanted, the general one behind it is.

odin-prover is written in Odin and only knows Odin. Examples from C, Java or WhyML are translated, never supported.

## The way of one run

| Step | Files | What happens |
| --- | --- | --- |
| Read | `main` `packages` `source_files` `proof_files` `clause_parser` `syntax_tree` | Odin's own parser reads the code, `clause_parser` the clauses |
| Collect | `collect` `names` | Each procedure and lemma with clauses becomes a `Theorem`. Names get their package in front of them |
| Execute | `theorems` `statements` `expressions` `calls` `loops` `endings` `ghosts` | The body runs once on unknown values. What has to be true becomes a `Check`: `path ==> condition` |
| Meaning | `clauses` `definitions` `induction` `procedures_in_clauses` | What a clause and a pred say, as a formula for Z3 |
| Values | `types` `values` `numbers` `bits` `reals` `strings` `unions` `maps` `lists` `subslices` | What an Odin value is for Z3 |
| Ask | `jobs` `proofs` `queue` `attempts` `choices` `solver` | One process for each theorem, one for each attempt. All attempts are in one queue, there are no stages |
| Make it easier | `products` `quantifiers` `instances` `witnesses` `frames` `bounds` `known_calls` `reals` | A question is changed into one that Z3 is better at |
| Find what is missing | `guesses` `guesses_from_clauses` `equations` `ideas` `automatic_lemmas` `discovery` `rewriting` | Invariants and lemmas that nobody has written. A proof decides if they are used |
| Say why not | `runs` `code_of_clauses` `libraries` `running/support` `small_world` `counterexamples` `explain` | The code is compiled with its clauses and runs with thousands of inputs |
| Keep | `cache` `memory` `questions` `knowledge` | What has worked, for the next time |

New to the clauses? [clauses.odin](clauses/clauses.odin) has all of them in one file that is proved.

A good order for reading: `theorems`, `statements`, `clauses`, `definitions`, `loops`, `queue`, `solver`, and then what you need.

To see one theorem from the outside: `-checks` lists what had to be proved, `-attempts` what was tried, `-log-trees` how a clause was read, and
`-log-z3` everything that Z3 was asked.

## What a proof is here

A check is proved if Z3 can't satisfy `path && !condition`. So **whatever gets into the path has to be true for every value**, also for the ones that
no program has. These have been real bugs, each of them made something false provable:

- `len(a[i:]) >= 0` as a fact. It isn't one for `i > len(a)`, and a clause can say `a[i:]` for any `i`.
- A fact of one branch that was also there in the other one, because its condition got lost when the formula was simplified.
- A `Zahl` is exact and an `int` wraps. A lemma about all `Zahl` says nothing about an `int` that has overflowed, and the other way round.
- `a[k:k][0]` read as `a[k]`: an index outside of a slice has to stay unknown, and has to be the same unknown thing everywhere.
- A `forall` in the body of a recursive function for Z3 5.1.
- A guess that was used although the run that should have thrown it out hadn't come to an end.

So for each new fact there are two questions: for which values is it wrong, and what could be proved then? The answer to the second one belongs into
`test/wrong` as a lemma whose name ends with `_wrong`. What isn't supported has to end in `unsupported()` or `clause_error()`, never in a formula that
is only nearly right.

## How to check a change

```sh
odin check .
```

```sh
make release
```

```sh
make wrong
```

That one prints nothing if all is well: every `_wrong` in there is false. It takes some minutes, for one folder there is `try.sh FOLDER`.

```sh
./odin-prover test/toccata -no-cache
```

Everything in there has to be proved. A change of the proofs themselves needs all of `test/`, where only `test/wrong`, `test/test.odin` and
`test/two_sum.odin` have something in them that can't be proved.

- Z3 is chaotic. Another name for a variable can make a proof ten times slower, so a single theorem says nothing about a change. Compare all of
  `test/`, a difference below 5 % is noise.
- Times only mean something if nothing else is running. There are three of us on 8 cores with 8 GB, so use `-jobs:2` for everyday work, and
  `quiet.sh` for whole folders, for `-o:speed` builds and for measuring.
- `-no-cache` for every comparison. For a really fresh start give it another home: `HOME=$(mktemp -d) ./odin-prover ...`.

## Traps

- **Nothing here is committed.** `git checkout`, `restore`, `stash`, `reset` and `clean` would destroy weeks of work. Copy a file before you try
  something with it.
- `-only:NAME` takes the lemmas above for granted, also the wrong ones. Something that is only proved with `-only` isn't proved.
- All `.odin` files of a folder are one package. Each experiment needs a folder of its own.
- After linking, macOS wants a signature: `codesign -s - -f NAME`. Without it the binary dies with exit code 139 and prints nothing. `make` does it.
- `learning/network.bin` and `built_in.odin-prover` are compiled in, so they only change something after a build.
- What a pred returns is only known if it is opened. `-> int` overflows as in Odin, `-> Zahl` and `-> Nat` are exact.
- Lemmas that need each other are proved together, see `prove_together` in `packages`. Nobody counts before all of them are right.
- A proof that suddenly takes no time at all is more often a contradiction in the path than a success. Ask it for `ensures 1 == 2`.

## Clauses that are worth something

`ensures result >= 0` is proved for a procedure that always returns 0. Say what the code calculates, with a pred that a reader would believe at once,
and then let odin-prover tell you if that is enough:

```sh
./odin-prover FILE -mutate
```

It makes small mistakes in the code and lists the ones that nobody would notice. When a proof fails:

- `-try` runs the code and shows an input that breaks a clause. Always begin with this one, most of the time the clause is wrong.
- `-inferred` prints the invariants that were found, so you see which one is missing.
- `-ask:"12: x > 0"` tells if something is always true at a line.
- `-hints` lists what isn't needed anymore. Then take it out.

An invariant in a `.odin-prover` file is anchored at the line of its `for`, counted from the line of the procedure, which is 1:

```
@(Verify=solutions.odin:waypoint_distance:3)
invariant 0 <= position && position < 6
```

Leave out the hash behind it, odin-prover adds that itself.

## Style

Short sentences in simple words, in comments and in messages. A comment says why, the code says what. Names are whole words. Something that is needed
twice becomes a procedure, something that is needed once stays where it is. Tabs, and lines of up to 150 characters. Look at a neighbour of the code
that you change and write it like that.
