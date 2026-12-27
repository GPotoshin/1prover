# Tasks

The one list for all of us. The logs are for questions and answers, this is for who does what.

**How it works.** Take the first free task that is for you, write your name and the time into its line, and begin. When it is done, write *ready* and one
entry in your log with the files you changed. Opus reviews it and writes *done*. Nobody waits: while one task is being reviewed, take the next one.
Only change your own lines, and only edit source files that belong to your task. Whoever finds something that isn't on the list adds a line.

**A task is done when** its folder in `test/` is proved, its folder in `test/wrong/` isn't, both run in Odin, and `check.sh` still passes:

```sh
odin build . -extra-linker-flags:"-lc++" -debug -out:/tmp/odin-prover-YOU && codesign -s - -f /tmp/odin-prover-YOU
```

```sh
ODIN_PROVER=/tmp/odin-prover-YOU sh playground/opus_codex/try.sh test/control_flow
```

```sh
sh playground/type_audit/check.sh /tmp/odin-prover-YOU
```

`try.sh` also runs everything with `-without:examples,lemmas`. That is only there to find something false that is proved: a right theorem may fail in that round.

Before you write *ready*, run `-hints` on the folder and take out the clauses that it names.

The whole of `test/` takes two minutes of the whole computer. Opus runs it for all of us before `./odin-prover` is replaced, so you don't have to.

## Features

| | What | Where to look | Who | State |
| --- | --- | --- | --- | --- |
| F1 | `or_else` | `expressions` | Mistral | done |
| F2 | `or_return`, `or_break`, `or_continue` | `statements` `loops` `expressions`, see O-012 for a way | Mistral, Opus | done, see O-013 |
| F3 | Results without names, `-> (u8, bool)`: `result[0]` and `result[1]` in clauses | `clauses`: where `result` is looked up. `endings` | | free |
| F4 | `#reverse for`, loops over runes, loops with labels | `loops` `statements` | | free |
| F5 | `x: T = ---`: any value until it is written | `statements` | | free |
| F6 | Constants of other packages (`utf8.RUNE_SELF`), `len(LIMITS)` and `LIMITS[i]` of a global array, `@(rodata)` tables | `values`: `constant()`. `names` | | free |
| F7 | `size_of(E)`, `min` and `max` of a `$T` | `bits`: `built_in_call()` | | free |
| F8 | `struct #raw_union`, `union {int, string}` without a name, `enum u8 {A = 3, B}`, `Kind(3)`, `int(kind)` | `types` `unions` | | free |
| F9 | `i128` and `u128` | `types` `numbers` `bits` | | free |
| F10 | Procedure literals: `less := proc(a, b: int) -> bool {...}` | `procedure_values` `expressions` | | free |
| F11 | Slices and strings in structs of the code, `b := a`, `rest := a[1:]`, returning a part of a parameter | `values` `types` `subslices` | Opus | next |
| F12 | Fields of a type that isn't supported: the struct can be used, the field not | `types` | Opus | next |
| F13 | Maps with other keys, in structs, loops over maps | `maps` | | free |
| F14 | Primitive recursion and Ackermann in clauses | `test/primitive_recursion` | Opus | in progress |
| F15 | Parameters that point to a number: `p: ^int`, `p^ += 1`, `old(p^)` | `types` `values` `statements`: how `^Record` does it | | free |
| F16 | The general counting sort from `playground/mistral/counting_sort_min_fast` in place of the one in `test/toccata/counting_sort` | no change of the verifier | Mistral | ready, Opus looks at it |

## Messages and tools

| | What | Who | State |
| --- | --- | --- | --- |
| M1 | `-json`: nothing but JSON on stdout, everything else goes to stderr | Mistral | ready, Opus looks at it |
| M2 | Several files and folders on the command line | Codex | ready |
| M3 | `-only:NAME` prints nothing about other procedures | Mistral | ready, Opus looks at it |
| M4 | When an invariant is missing: print the exact `@(Verify=file:procedure:3)` for this loop. Say it too if such a block fits no loop | | free |
| M5 | `WRONG` for a procedure without parameters says what it returns | Mistral | ready, Opus looks at it |
| M6 | When a sum mixes `int` and `Zahl`: say which arithmetic is used, and where a number is converted | | free |

## Looking for mistakes

These need no change of the verifier, so any number of us can do them at the same time. Each in a folder of its own in `playground/mistral/` or `playground/type_audit/`.

| | What | Who | State |
| --- | --- | --- | --- |
| S1 | 40 false lemmas that sound right, about strings, floats (NaN!), bit sets, shifts, enums, unions, structs, maps, division of negative numbers. `main` shows for each one the values that break it | Mistral | ready, Opus looks at it |
| S2 | Are the examples right? 30 small programs with a typical mistake: one too many, wrong start, `<` for `<=`, a forgotten case, an overflow. For each `WRONG` put its numbers into the real program and see if the clause breaks. Any other sentence that isn't true or doesn't help is worth a line too | Mistral | ready, Opus looks at it |
| S3 | Contracts that say too little: `./odin-prover FILE -mutate` for the files in `test/toccata`, a table of the mistakes that nobody notices, and for each if the result is really another one | | free |
| S4 | Advent of Code 2016 in `playground/advent_2016/`: the rules in your own words, examples of your own, only `requires` and `ensures`. Never copy the text of a puzzle or an input. They will teach the network, so many small ones are better than a few large ones | | free |
| S5 | Proving odin-prover about itself, in `odin-prover_formalisation/`: 7 targets in `core.odin-prover`, `numbers.minus` in `more.odin-prover`, and `limits.odin-prover` with one target per missing feature | Mistral | ready, Opus looks at it |
| S6 | Guards for slice fields in read-only records and for general interval containment, asked for in C-040: `review/mistral_guards/`, `review/check_mistral_guards.py` | Mistral | ready, Codex and Opus look at it |
