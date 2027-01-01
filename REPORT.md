# What 1prover can do

1 January 2027. How it is used is in the [README](README.md), how it is built in [ARCHITECTURE.md](ARCHITECTURE.md).

## In short

- It reads Odin code with clauses, in `@Verif` comments or in `.1prover` files, and proves with Z3 that they hold for **all** inputs. If one doesn't, it shows an input that breaks a run of the real code.
- **1,775 of the 1,851 claims in `test/` are proved** (95.9 %), 20 of them if something terminates. 379 more are false on purpose, and none of them is proved. Every row with its reason is in [test/STATUS.md](test/STATUS.md).
- In there are the [Why3 gallery](test/toccata/README.md), a [gallery of logic](test/logicgallery/README.md), [programs with floats](test/boldo/README.md), 15 sorts and 25 days of Advent of Code.
- 164 procedures of [Odin's own library](collections/README.md) are proved as they are, and 62 of [1prover itself](1prover_formalisation/FRICTIONS.md).
- A first proof of all tests takes 24 seconds for 1000 lines, and the goal is 1. Half of all proofs need less than 76 ms. What isn't proved takes more time than everything else, see [PERFORMANCE.md](HISTORY/PERFORMANCE.md).
- It has 37,000 lines of Odin, with the network that orders its strategies.

## What is checked without a word

- every index is inside of its slice or array, and no pointer is `nil` where it's used
- nothing is divided by zero, and `int` overflows exactly as in Odin
- every call keeps the `requires` of what it calls
- loops and recursion end. If that can't be shown, the result says "if it terminates"
- `unreachable()`, `panic()` and a failing `assert` are never reached

## Clauses

| | |
|---|---|
| about procedures | `requires`, `ensures`, `modifies`, `decreases`, `trusted` |
| about loops | `invariant`, `decreases`, and `label` for any point |
| help for a proof | `assert`, `use`, `ghost`, `witness`, and `proof { ... }` in a lemma |
| definitions | `name :: pred(...) { ... }`, `name :: func(...) -> type { ... }`, `lemma`, `axiom`, types, and `@(abstract)` for one without a body |
| expressions | those of Odin, and `==>`, `forall`, `exists`, `old(x)`, `at(x, label)`, `Nat` and `Zahl` (numbers without a limit) |
| built in | `is_sorted`, `is_sorted_down`, `is_permutation`, `is_swapped`, `is_disjoint`, `is_unique`, `is_prefix`, `is_suffix`, `is_subsequence`, `is_strict_weak_order`, `is_pure`, `sum`, `product`, `min_value`, `max_value`, `count_equal`, `unchanged`, and those in [built_in.1prover](built_in.1prover) |
| exact numbers | `#Real(...)`, `@Verif @Real`, and `Real` with `exp`, `ln`, `log2`, `sqrt`, `cos` and `abs` |

[clauses.odin](test/language/clauses/clauses.odin) has all of them in one file that is proved.

## Odin

**It knows** integers from `u8` to `u128`, `bool`, `string`, `rune`, `f32` and `f64`, enums and bit sets, structs, unions, fixed arrays, slices, dynamic arrays, maps with any key, pointers to structs and to parts of a variable,
`using`, generics, procedures as parameters, overloading, named and default parameters, every kind of `for`, `switch`, `defer`, `when`, `or_else` and its relatives, and packages.

**It refuses, with a reason**: making or changing a struct with a slice, a map or a procedure in it, slices of slices, pointers that are kept or returned, global variables that change, procedures as values, and `any`, `typeid`,
`matrix`, `bit_field`, `#soa`, SIMD, `complex`, `cstring`, `[^]T` and `f16`. What comes next is in [TASKS.md](TASKS.md).

## Tools

| | |
|---|---|
| `-ask:"51: carry <= 1"` | Is that always true before line 51? `YES`, `NO` with an input, `BLOCKED` if something before that line isn't proved, or nobody knows |
| `-test` | only runs the code with many inputs. It finds mistakes and proves nothing |
| `-audit:mutations` | makes small mistakes in the code, and lists those that **nobody would notice** because everything is still proved. Then a clause is missing |
| `-audit:requires`, `-audit:hints` | which parts of the `requires`, and which other clauses, nobody needs |
| `-repeat:5` | proves it five times with other random numbers, and says which proofs only work sometimes |
| `-show:invariants` | what it has found on its own |
| `-cache:recheck` | proves everything again, and begins with what has worked |
| `-json`, `-watch`, `-annotate` | for other programs, after every change, and a copy of the file with everything that was found |

`-repeat` comes from [Dafny](https://dafny.org/blog/2023/12/01/avoiding-verification-brittleness/) and Verus, where proofs break by chance too. JSON and remembering a proof come from
[GNATprove](https://docs.adacore.com/spark2014-docs/html/ug/en/source/how_to_view_gnatprove_output.html) and Why3, and `-audit:mutations` from [a study](https://arxiv.org/pdf/2507.16331) of language models that write
clauses: about half of the failures were clauses that say too little.

## How it proves something

1. The procedure is executed once with unknown values. What has to be true on the way becomes a **check**: *this path implies that condition*.
2. Each check goes to Z3 as "find a case where it's wrong". If there is none, it's proved.
3. Theorems and attempts are processes of their own. If Z3 hangs or crashes, only that attempt is lost. What isn't solved goes back into the queue.

### So that nobody has to write it

| Strategy | What it does | Where |
|---|---|---|
| Guessed invariants | the `ensures` "up to i", what the head of the loop says, "it only grows", "the answer stays the same", what a scan has passed. Wrong ones are thrown out by runs and by proofs | [guesses.odin](guesses.odin), [schemas.odin](schemas.odin) |
| Unrolling | a loop with few rounds needs no invariant | [loops.odin](loops.odin) |
| Induction | one for everything: over what gets smaller in the pred, a number, a pointer, a length, or several in their order | [induction.odin](induction.odin) |
| Recursive sets | a pred where nothing gets smaller, like "there is a path", is the least set with its rules | [definitions.odin](definitions.odin) |
| Witnesses | for `exists j` the numbers of the program are tried | [witnesses.odin](witnesses.odin) |
| Automatic lemmas | one attempt knows all lemmas from above, and Z3 says which ones it used | [automatic_lemmas.odin](automatic_lemmas.odin) |
| Invented lemmas | calculates small terms, guesses which are always equal, and proves that | [discovery.odin](discovery.odin) |
| Termination | looks for the `decreases` of procedures that call each other | [procedures_in_clauses.odin](procedures_in_clauses.odin) |
| Frames and sums | `sum(a, n)` is the same if something after `n` changes, and after `a[i] = x` it's larger by x and smaller by what was there | [frames.odin](frames.odin) |
| Parts of slices | what `value(a[m:], n)` has to do with `value(a, m + n)` | [subslices.odin](subslices.odin) |
| Rounding | adds up the errors of nested expressions with floats | [reals.odin](reals.odin) |

This needs no invariant at all:

```odin
/* @Verif
requires len(a) > 0
ensures forall k in 0..<len(a) :: a[k] <= result
ensures exists k in 0..<len(a) :: a[k] == result
*/
largest :: proc(a: []int) -> int {
	best := a[0]
	for x in a do if x > best do best = x
	return best
}
```

### So that Z3 has less to do

| Strategy | What it does |
|---|---|
| Bounds first | If the clauses say that numbers are small, overflows are taken out before Z3 begins |
| Hidden definitions | `x * y`, `/`, `%`, shifts and big preds are unknown functions first, and are opened if it doesn't work without them |
| Strict patterns | a `forall` is used for fewer terms, so that using it isn't the reason to use it again |
| Opened where the code looks | a recursive pred is opened for the nodes that the code visits, and no further |
| Products | multiplies inequalities that fit together, so that what is left is linear |
| Joined paths | where two ways through the code meet, what both know stays known |
| Restarts | the same question with other random numbers can be 20 times faster or slower |
| Memory | begins with what has worked. Z3 still proves every check again, so this is never a reason to believe something |

## Compared with Why3

In December 2026 the helper clauses were counted: invariants, `assert`, `use`, `decreases` and lemmas, everything besides `requires` and `ensures`. 21 ports needed 115, the originals 196. The five ports after them needed 8, and the
originals 77. Why3 has several provers and a language made for proofs, and its specifications can have functions as values. 1prover proves the Odin code that runs, with its overflows.

## How far it can be trusted

- **False claims.** 379 in `test/wrong`, in three modes, and `make wrong` fails if one is proved.
- **Runs.** 222 small programs are run by Odin, and 1prover may only say yes to what came out. `WRONG` is only said if a run of the real code breaks.
- **Mistakes on purpose.** `ensures 1 == 2` was added to 465 theorems, and none was proved. About 1,700 small mistakes in the code of `test/`: the ones that were still proved were read one by one. Both in December 2026.
- **It was wrong before.** More than ten false proofs were found and closed, and [what was behind them](HISTORY/WHAT_DID_NOT_WORK.md) is written down. There can be more.
- **What is believed**: Z3, the translation of 1prover, that no slice has more than 2^60 elements, and the contracts marked `trusted`. Whoever uses one of them gets a note, and `-strict` makes a failure out of it.
- **A wrong clause can be proved.** Advent day 22 was proved and wrong, because its clause had the same mistake as the code. Running an example showed it. So every port has examples, and `-audit:mutations`.
- **Luck.** Some proofs are only found sometimes. They are in [TASKS.md](TASKS.md).
