# Examples: the 23 folders that were ported for verification only

On 2026-12-27 these 23 folders under `test/toccata/` were brought to the same shape as the rest of the tree: a port with
its clauses in `<name>.odin`, and the runnable example in `examples.odin`.

`add_list` `algo63` `algo64` `algo65` `alpha_beta` `anagrammi` `aqueue` `arm` `array_max`
`assigning_meanings_to_programs` `balance` `bfs` `checking_a_large_routine` `counting_sort` `decrease1` `dfa_example`
`dijkstra` `disamb` `division` `double_wp` `duplets` `edit_distance` `equality_up_to_spaces`

State now: **22 of the 23 have an `examples.odin` that runs, and `odin run test/toccata/<name>` exits 0 for every folder
except `disamb`**, which has no procedure to call (see below). Twelve examples were written from scratch; in ten folders
the `main` was moved out of `<name>.odin`.

## What an example is here

`examples.odin`, `package <name>`, one `main` that calls the ported code on two or three small inputs and checks the
result with `assert`, printing what it did with `fmt.println`. Deterministic: no clock, no random seed that is not
fixed. The reference pair is `test/toccata/bubble_sort/examples.odin` and `test/toccata/selection_sort/examples.odin`.

Nothing in an example is claimed: the clauses live in `<name>.odin` and the example only checks at run time, including
the spots the clauses deliberately do not claim (the float sum of `add_list`, the clamped result of `search` in
`alpha_beta`).

## The 23 folders

| folder | port / example lines | example | what it shows |
|---|---|---|---|
| `add_list` | 64 / 62 | moved out of `add_list.odin` | the Why3 list of integers and floats, both sums, plus the empty list, only-integers, one element, exactly representable floats, and the `[1.0, 1e16, -1e16]` case where the two ways differ |
| `algo63` | 64 / 104 | moved out | `partition` with its three runtime checks on many random parts, fixed seed |
| `algo64` | 83 / 100 | moved out | `quicksort` and `qs`, checked against sorting a copy, fixed seed |
| `algo65` | 77 / 83 | moved out | `find` checked against sorting the part, fixed seed |
| `alpha_beta` | 65 / 35 | **written** | a tree worth 3/5/7: `evaluate`, `search_all` and a windowed `search`; a window below the value stops at the bound |
| `anagrammi` | 34 / 24 | **written** | the 24 lines, each a permutation of 1..4, strictly increasing |
| `aqueue` | 61 / 32 | **written** | `[10, 20]`, then 30 and 40 at the back: the rebalancing gives 20, 30, 40, and the old queue is untouched |
| `arm` | 105 / 62 | moved out | the sort with its two loop counters, `ldr`/`str`/`cmp`, and the two paths of the assembly-level proof |
| `array_max` | 10 / 16 | **written** | six arrays, `a[index_of_max(a)]` is `slice.max(a)` |
| `assigning_meanings_to_programs` | 36 / 32 | moved out | Floyd's `sum` over `a[1..n]` and the division |
| `balance` | 134 / 55 | **written** | the pan outcomes, `solve3`, `solve8`, `solve12` (lighter and heavier), and the `no_cheating.odin` version |
| `bfs` | 48 / 25 | **written** | distances 0/1/2 on 0→1→2→3 with the 0→3 shortcut, and −1 when nothing can be reached |
| `checking_a_large_routine` | 45 / 24 | moved out | Turing's two routines against `factorial` for n = 0..20 |
| `counting_sort` | 151 / 67 | moved out | both variants against `slice.sort`, then the `[0, 1, 0]` harness |
| `decrease1` | 45 / 63 | moved out | both searches against the first zero counted naively, from every starting point |
| `dfa_example` | 68 / 56 | moved out | both states over every word of up to four letters, against the words that end with a 1 |
| `dijkstra` | 69 / 39 | **written** | distances where 1+1 beats the direct edge of 4, `FAR` for a vertex on no edge, and `nearest` walking down to −1 |
| `disamb` | 22 / — | **none** | nothing to call, see below |
| `division` | 22 / 29 | **written** | quotients and `hoare`'s quotient and remainder, checked against `x == r + y*q` |
| `double_wp` | 223 / 92 | **written** | a 45-line stack machine runs the compiled code: straight-line, a `while`, an `if` that is always jumped over |
| `duplets` | 23 / 26 | **written** | three inputs, the exact `(x, y)` returned |
| `edit_distance` | 47 / 24 | **written** | insert/delete distance: 0, 3, 2, and 5 for kitten/sitting, plus symmetry and the `len(a) + len(b)` bound |
| `equality_up_to_spaces` | 21 / 23 | **written** | spaces ignored anywhere, other differences still false |

`double_wp` is the long one because the port is a compiler: without writing out the machine of the clauses there is
nothing to run, so the example carries a small interpreter (the `after` relation of the clauses, as code).

## The ten folders whose example used to sit inside the port

`add_list` `algo63` `algo64` `algo65` `arm` `assigning_meanings_to_programs` `checking_a_large_routine`
`counting_sort` `decrease1` `dfa_example` each ended with `main :: proc()`. A second `main` in the same package is a
redeclaration (`Error: Redeclaration of 'main' in this scope`), so the example could not exist beside it: the `main`
moved out.

| folder | what moved into `examples.odin` |
|---|---|
| `add_list` | `import "core:fmt"`, `EPS`, `list_of`, `main` |
| `algo63` | `fmt` + `slice` imports, `same_elements`, `permut_sub_holds`, `check_partition`, `main` (`core:math/rand` stays in the port: `random` needs it, so both files import it) |
| `algo64` | `fmt` + `slice` imports, `same_elements`, `permut_sub_holds`, `check_quicksort`, `check_qs`, `main` |
| `algo65` | `fmt` + `slice` imports, `same_elements`, `permut_sub_holds`, `check_find`, `main` |
| `arm` | `import "core:slice"`, `main` — the port now has no imports at all |
| `assigning_meanings_to_programs` | `import "core:fmt"`, `main` |
| `checking_a_large_routine` | `factorial`, `main` (neither file imports anything) |
| `counting_sort` | `fmt` + `slice` imports, `check_both`, `main` |
| `decrease1` | `import "core:fmt"`, `contract_holds`, `main` |
| `dfa_example` | `import "core:fmt"`, `word_of`, `main` |

What moved was decided by use: a helper stayed if the ported code calls it (`exchange`, which `partition` uses in
`algo63`–`65`), and went if only the example did (`factorial` in `checking_a_large_routine`, `word_of` in `dfa_example`,
the `check_*` harnesses). An import stayed if a ported procedure uses it: `core:math/rand` for `random` in
`algo63`–`65`, and nothing else — `arm.odin` now has no imports at all.

The ports lost lines and nothing else: `diff` against a copy taken before the move shows **no added line at all** in
eight of them, and the two exceptions are comments, not code — one line of `add_list`'s header ("tested at run time in
`main`" → "in `examples.odin`") and two lines of `arm`'s comment about the loop counters (`main()` → `examples.odin`,
rewrapped). The `@Verif` marker count is unchanged everywhere (`arm` 15, `counting_sort` 23, `add_list` 4, and so on),
and no clause or verified procedure was touched.

`odin run` output before → after the move, byte for byte:

| folder | before | after |
|---|---|---|
| `add_list` | `add_list: all assertions hold` | identical |
| `algo63`, `algo64`, `algo65` | `ok` | identical |
| `arm` | nothing | identical (still silent) |
| `assigning_meanings_to_programs` | `assigning_meanings_to_programs: all assertions hold` | identical |
| `checking_a_large_routine` | nothing | identical (still silent) |
| `counting_sort`, `decrease1`, `dfa_example` | `ok` | identical |

## `disamb`: no example, and that is the honest shape

`disamb/disamb.odin` declares `Token :: enum { Int, Plus, Left, Right }` and then everything else — `is_sum`,
`is_left_sum`, `is_term` and the three lemmas — is inside one `/* @Verif */` block. There is no procedure anywhere, so
there is nothing for an example to call:

```
test/toccata/disamb/disamb.odin(1:1) Error: Undefined entry point procedure 'main'
```

Writing a `main` there would mean re-implementing the predicates in the example and checking my own code, which proves
nothing about the port. A folder with only `@Verif` preds and lemmas is a legitimate shape; its `FRICTIONS.md` says so.

## Verification

- `odin check test/toccata/<name>`: clean for all 23 except `disamb` (no entry point, as expected).
- `odin run test/toccata/<name>`: exit 0 for 22 of 23; `disamb` is the exception above.
- Compiler: `odin version dev-2026-12-nightly:709b1cf`, also at `/usr/local/Paquets`.
- Beyond the examples, the ports were cross-checked once with throwaway files (since deleted) against independent
  answers: `solve3`/`solve8`/`solve8_blind`/`solve3_blind` on every position and `solve12` on all 24 light/heavy
  cases — 0 wrong; `dijkstra` against a Bellman-Ford reference on 94 (graph, n, source) combinations — 0 differences;
  `bfs` against a queue BFS on 231 (graph, n, s, t) — 0; `edit_distance` against `len(a) + len(b) - 2 * LCS` on 121
  pairs — 0; `array_max` on all 120 arrays of length 1..4 over {-1, 0, 1} — 0; `aqueue` against a model over 400 mixed
  push/pop steps, counters re-checked each step — 0; `alpha_beta`'s `search` against `clamp(evaluate)` on 9 trees and
  10 windows — 0; `double_wp`'s machine on an `if … && …` program — 0.

## What looks wrong in the ported code, and was left alone

- **`alpha_beta`**: `worth` clamps with `max(p.id, -INF)`, so `worth(Position{min(int)})` is `min(int) + 1`: the one
  position value the port cannot report. `evaluate` and `search` also end with a `return -INF` that is dead code (the
  switch covers both union members).
- **`disamb`**: no procedure at all, see above.
- **`arm`** and **`checking_a_large_routine`** print nothing; their examples only assert. Deterministic, but silent
  beside the `ok` of their neighbours.
- **Memory**: `bfs`, `dijkstra`, `duplets` and `edit_distance` allocate with `make` inside the called procedure and never
  free (`steps`, `d`, `done`, `seen`, `row`). Harmless in an example, a leak per call in real use.
- **Contract-only guards**: `aqueue`'s `first` and `without_first` dereference `q.front` with no nil check, and
  `duplets` leaves `y == -1` when only one double exists. Both are exactly what the `requires` say, so they trap only
  callers who break the contract.

## One thing to repair by hand: ten `FRICTIONS.md` files were truncated

While rewriting the one-line note at the end of them, a `perl -i` substitution failed and the `-i` truncated the output
file: all ten `FRICTIONS.md` of the folders in the "moved out" table above became 0 bytes. They were untracked, so the
commit has nothing (`git show HEAD:test/toccata/add_list/FRICTIONS.md`: "exists on disk, but not in 'HEAD'" — that was a
read-only probe; no repository state was changed). What is there now:

- `add_list/FRICTIONS.md` — restored **verbatim** from this session's own read of the file, plus the new note. Diffing
  it against the playground revision shows only two differences: the phrase `"if no float is NaN or infinite"` (which
  the real file had, the playground one says "gets too big") and the new note.
- the other nine — restored from `playground/mistral/toccata-next/<name>/FRICTIONS.md`, their only surviving revision,
  plus the new note. **These may be missing revisions made after they were copied into `test/toccata/`**; for example
  the playground `arm` says 165 lines of Odin where the pre-split file had 163. If the exact text matters, restore those
  nine from the session that wrote them.

In all ten the size claim was made true again — "120 lines of Odin as ported (64 now that the example is in
examples.odin)", and the same in `arm`, `assigning_meanings_to_programs` and `checking_a_large_routine` — and the old
"No `examples.odin`" bullet was replaced by a line saying where the runnable check now lives.

## Reproducing

```sh
odin check test/toccata/<name>
odin run test/toccata/<name>
```

`disamb` fails the second one by design. For a clause audit, `./odin-prover test/toccata/<name> -all -no-cache` sees only the
port now, since the `main` with its asserts is no longer in the verified file.
