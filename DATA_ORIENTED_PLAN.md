# Data-oriented design for odin-prover: the plan, and what came out

24 December 2026. All five steps are done. The part about the time was measured before them.

## In short

- **Compact structs make nothing faster here.** Tried first in a copy, with 127 `bool` fields moved so that no struct has holes, and seen again
  after the change: the same time for loading and for proving.
- **What pays is another rule of data-oriented design: look at what really happens to the data, and do it once.** That is steps 1 and 2.
- The structs were hard to read, and that is what steps 3 to 5 are for.

| Step | Predicted | Came out |
|---|---|---|
| 1. Remember the paths | loading 254 → 105 ms | 260 → 105 ms |
| 2. `make release` | 105 → 34 ms | 105 → 35 ms. A cached run of `test/toccata`: 246 → 45 ms |
| 3. Groups | no struct with more than about 25 fields | the biggest one of these has 19 |
| 4. One state | 4 fields less | 12 `bool`s in three structs became 2 enums |
| 5. Compact | `Check_State` 104 → 72, `Value` 88 → 56 | exactly that, and `Check` 184 → 136 because there is a `Value` in it |
| Time of the proofs | the same | the same |
| Lines | not more | 107 more of 15,500, most of them are the heads and comments of the groups |

## The practices, and what they mean here

| Practice | Here |
|---|---|
| **Measure first**, predict the gain, and check it afterwards | done below, and every step has a number that it must reach |
| **Where there is one, there are many.** Size only matters times the count | there is 1 `Verifier` for each package, but 17,900 `Ast_Node` and 82,000 nodes of Odin's own parser |
| **Do repeated work once** | the path of 99 files is asked for 2,121 times |
| **A `bool` often means that there are two kinds of things.** A list or a state is better than flags | six flags of a theorem were really one state |
| **Hot and cold apart:** what is used together stands together | `Theorem` has about 15 fields that only matter if a clause uses the procedure |
| **Flags in a `bit_set`** | right for `Check_State`, and `Ast_Node` has one already |
| **Indices instead of pointers** | not here: the terms belong to Z3, and *measured*, one table with indices instead of four maps gave 0 % |
| **Struct of arrays** (`#soa`) | not here: no loop goes over many elements and only needs one field |

The sources don't agree about everything: matklad uses small indices by default, the DoD book only after measuring. For Odin's compiler I found no
hint that it changes the order of fields, and the holes in our structs show that it doesn't.

## Where the time goes

| | Time | Who |
|---|---|---|
| Load all of `test/` | 254 ms | 150 ms the paths, 70 ms because the build isn't optimized, 34 ms the rest, spread over everything |
| Prove, for example the sorts | 7.6 s | about 80 % Z3's search, 10 % Z3 getting ready, 10 % odin-prover and the start of the processes |
| Execute a theorem | 3 to 6 ms | odin-prover |
| Start an attempt | 0.36 ms | the operating system, the same with 34 MB and with 66 MB of data |

So smaller data can't make the proofs faster: they wait for Z3. That is also why starting the attempts doesn't get cheaper with less memory.

## The biggest structs

| Struct | Bytes before | after | How many |
|---|---|---|---|
| `Package` | 2752 | 2712 | 1 for each package |
| `Verifier` | 2376 | 2336 | 1 for each package |
| `Theorem` | 1216 | 1128 | about 300 |
| `Pred` | 536 | 520 | some hundred |
| `Check` | 184 | 136 | up to some hundred for each theorem |
| `Ast_Node` | 168 | 160 | 17,900 |
| `Binding` | 112 | 80 | one for each variable and state |
| `Check_State` | 104 | 72 | as many as `Check` |
| `Value` | 88 | 56 | passed on everywhere |

## The steps

### 1. Remember the absolute paths

`absolute_path()` in `proof_files.odin` has a map from each path to the absolute one.

### 2. An optimized build

`make release` takes 22 s instead of 1.2 s, so `make` stays as it was for working on odin-prover.

### 3. Groups

The fields of a group stand next to the code that works with them, and `using` keeps `verifier.checks` and `theorem.spec` as they were:

| Struct | Groups |
|---|---|
| `Verifier`, 83 fields | the package itself, `Proof`, `Execution` (explain.odin), `Known_Types` (types.odin), `Quantified` (quantifiers.odin), `Hard_Parts` (bits.odin), `Known_Facts` (built_in_facts.odin), `Defined_Procedures` (procedures_in_clauses.odin) |
| `Theorem`, 63 fields | the names, `Signature`, `Written`, `Progress`, `Used_In_Clauses` (procedures_in_clauses.odin) |
| `Pred`, 30 fields | what is written, `Declared_Pred`, `Pred_Copies` |

### 4. One state instead of flags

- `Proof_State` of a theorem: `Not_Needed`, `Skipped`, `Not_Tried`, `Postponed`, `Not_Proved`, `Proved`, `In_Cache`. Before, that was `is_needed`,
  `skipped`, `tried`, `is_postponed`, `proved` and `from_cache`, where most of the 64 combinations made no sense.
- `Job_Kind` of a job: `Whole`, `First_Try`, `Second_Try`, `Quick`, `Exploring`. Before, that was 4 `bool`s.
- `has_failed` and `is_second_try` stay. They aren't states: the first one says how it was at the beginning of a round, so that the proofs of a round
  don't depend on which one is ready first. The second one says what a proof may use, also later.

### 5. Compact where there are many

- `Check_State`: 10 `bool`s are one `bit_set[Check_Flag]`. `if .Proved in state.flags` reads well.
- `Ast_Node`: `is_range` and `is_inclusive` are in the `Traversal_Flags` now.
- `Value`: `member`, `choice`, `elements`, `procedure` and `function` are one union, `Special`. A value has only one of them.
- `Check`, `Attempt`, `Type`: the `bool`s last.

## Two mistakes that came up

- **`Error: canceled`.** When the time of an attempt was over just after Z3 had answered, the interrupt hit the next call instead, and Z3 ended the
  attempt. It was never a wrong proof, but a lost one. Now only the solver that is running gets interrupted. To check it, every answer was followed by an
  interrupt: the old way lost 10 of the 26 proofs of the sorts, the new way none. That was still not all of it: Z3 has threads of its own, and the
  interrupt could be at work in one of them while the solver was already gone, which crashed. Now the end of an attempt waits for it.
- **Made by step 4, and fixed:** after a crash the state was empty, and that is `Not_Needed`, so the theorem was missing in the results. Now it's "not
  verified" again, checked with a forced crash.

## What was left out

- **`i32` instead of `int`** for lines and offsets: at least 10 places already need a cast for the tokens alone, for 0 ms.
- **`#packed`, bit fields, pointers as indices**: more code, no gain.
- **A solver of Z3 that is prepared once for all attempts.** *Measured:* 2 % less work of our own, but Z3 found some proofs later.
- **Reading numbers from Z3 faster, or each only once.** *Measured:* 1 to 4 % of a part that takes 0.9 s.

## Sources

- [Data-Oriented Design, Richard Fabian](https://www.dataorienteddesign.com/dodbook/): [existential processing](https://www.dataorienteddesign.com/dodbook/node4.html), [optimisations](https://www.dataorienteddesign.com/dodbook/node9.html)
- [Revisiting Data-Oriented Design](https://accu.org/journals/overload/30/167/teodorescu), about the principles of Mike Acton
- [Flattening ASTs, Adrian Sampson](https://www.cs.cornell.edu/~asampson/blog/flattening.html): 2.4 times faster, with 100 million nodes
- [A parser of the Roc compiler](https://hackmd.io/@Q66MPiW4T7yNTKOCaEb-Lw/ryfenBCO5): 1.12 times faster, and "not always worth it"
- [Newtype index pattern, matklad](https://matklad.github.io/2025/12/23/zig-newtype-index-pattern)
- [Odin overview](https://odin-lang.org/docs/overview)
