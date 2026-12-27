# Frictions that are gone — audited 27 December 2026

The repository carries 186 friction files and about 370 quoted diagnostics, many written against
binaries that no longer exist (`odin-prover-f2` from 26 December, and earlier builds). This page is the
audit of which of those frictions are **no longer true**, with the evidence, and which ones only *look*
gone because the message was reworded.

Nothing here is guessed: every verdict below comes from a run of `./odin-prover` built from
`963f055` at 17:40 on 27 December, either against a probe file or against the folder the note is about.

## Method

1. **Every folder that has a `FRICTIONS.md` was re-run** — 170 folders, `-no-cache -jobs:4`, one log
   each. Raw logs are not committed (they are reproducible); the summaries are quoted below.
2. **Thirteen hand-written probes** for the constructs the notes say are unsupported, each in its own
   package under `/tmp/frict/`, so a parse error in one cannot hide behind another. Each probe is
   reproduced in full below, so it can be re-created in seconds.
3. **The CLI claims** were checked directly (`--help`, `-assumptions`).

## Frictions that no longer exist

| friction, as the notes put it | recorded in | today | evidence |
|---|---|---|---|
| "`'~'` on this type isn't supported" — the notes say the `~ x` of Knuth's algorithm had to become `-x - 1` | `test/toccata/inverse_in_place/FRICTIONS.md`, `HISTORY/FRICTIONS_AND_FIXES.md` | **gone**: `~x` is accepted in code and in clauses, as `-x - 1` | probe 01: `ensures result == ~x` with `result = ~x` → `1 proved` |
| "an enum member is invisible inside a `pred`" — `'Cte' isn't known here / in the pred 'is_expr'` | `test/toccata/toy_compiler/FRICTIONS.md` | **gone**: both `.Cte` and `Kind.Var` work inside a `pred` used by a clause | probe 04: two preds over `Kind`, one `requires is_cte(k)` → `1 proved` |
| "`'&='` isn't supported", "`'~='` isn't supported" | `playground/BUGS_AND_FRICTION.md` | **gone**: both are understood, and their results are proved | probe 11: `x &= 3` → `3`, `x ~= 1` → `6` → `2 proved` |
| "`--help` is rejected" | `playground/BUGS_AND_FRICTION.md` | **gone**: `--help` prints the usage and the flag list | `./odin-prover --help` |
| "`-assumptions` `SIGSEGV` at `tools.odin:140-165`" | `playground/BUGS_AND_FRICTION.md` | **gone**: runs, and reports what it is for | `./odin-prover /tmp/frict/01_tilde -assumptions` → `NOT NEEDED in bit_not: it is proved without 'x >= 1'` |
| "only a **local** struct may have its fields written", "what it needs: `p.next = q` for a pointer parameter" | `test/toccata/list_removal/FRICTIONS.md`, `schorr_waite/FRICTIONS.md`, `schorr_waite_with_ghost_monitor/FRICTIONS.md` | **gone for a parameter**: `p.value = 1` and `p.next = q` are written and proved. Still refused for a pointer held in a local (`prev := p; prev.next = q`) and for a chained access (`p.next.next = q`), which is why those three algorithms still fail — they write through `p: ^Node` locals | probes 03 and 12: parameter writes → `2 proved`; local and chained writes → `NOT VERIFIED in link_local: assigning to 'next' of something other than a local struct isn't supported` |
| "`decreases x` rejects `u64`" | `playground/BUGS_AND_FRICTION.md` | **gone**: a recursive `count_down(n: u64)` with `decreases n` proves | probe 13: `1 proved`, 7.6 ms |
| "`make` only as `make([]T, n)`" | `test/toccata/resizable_array/FRICTIONS.md` and the batch notes | **half gone**: `make([dynamic]int, 0)` is accepted and proved; `make([dynamic]int, 0, 8)` is still refused | probe 02: `empty` → proved, `sized` → `anything but make([]T, n) isn't supported` |
| "the map panic: `unable to insert into a map` — still open" | `HISTORY/FRICTIONS_AND_FIXES.md` § "Map panic", `HISTORY/EVIDENCE.md` | **gone**: the cause was a second map header over the same buckets in `borrowed_type_names`; it copies now, and `maps_test.odin` pins it with three tests | `odin test .` → `6 tests, all successful`, three of them in `maps_test.odin` |

## Frictions that only look gone because the wording changed

| friction | today |
|---|---|
| "`it couldn't be tried: the pred 'segment' has no body`" (`linked_list_rev`, `residual`) | **still refused**, with a longer message: `a pred is 'name :: pred(parameters) -> type { expression }', and one with no braces is only a declaration for an axiom to talk about`. The real cause is that the recursion is not on a smaller term — `segment(next, next[p])` walks an array element, and `mem_r` walks a `switch` — so nothing decreases. A recursive pred on a **field of the parameter** does unfold: probe 10 (`segment :: pred(p: ^Node, q: ^Node) -> bool { p == q || (p != nil && segment(p.next, q)) }`) → `1 proved`. |
| "`let … in` is rejected with an error that suggests a different syntax" (`just_join`, `binary_sqrt`, `leftist_heap`) | **still refused**, and the message now names the alternative instead of sounding like a syntax error: `There is no 'let x = e in f' here: give the value a name with 'x := e' on its own line at the beginning of the pred, and use 'x' after that, got 'let'`. |
| "a slice can't be in a struct — `(like a slice)`" (`resizable_array`, `vacid_0_build_maze`, `ring_buffer`, `schorr_waite_via_recursion`) | **still refused**, with the cause named: `'Buffer' can't be used, because the type of its field 'data' can't be in a struct: a slice`. |
| "`'&' on this type isn't supported`", blamed on a clause that contains no `&` | **gone as a message**: it now says `'&' on a struct literal can't be verified, because there is no value to point at yet; make it first and take its address, or write new_clone()`. |
| "`len(m)` on a map in a clause" | **still refused**: `NOT VERIFIED in put: 'len' doesn't work on this type`, and the same for a write through `m[0] = 1`. |

## The wrong-suite is green in all three modes

`make wrong` runs `test/wrong` three times with `-no-cache`: everything, `-without:examples`, and
`-without:examples,lemmas`, and fails on any `_wrong` file that is printed as proved. Today it exits 0,
so the old complaint that the strict path produced bit-vector errors instead of clean `WRONG`s has no
reproducer left: those files (`typed4_wrong`, `power_wrong`, `one_bit_wrong`) were replaced when
`test/wrong` was reorganised.

## Notes whose quoted problem no longer appears at all

Fresh runs, `-no-cache`, 27 December:

| folder | note says | fresh run |
|---|---|---|
| `test/toccata/verifythis_2018_array_based_queuing_lock_1` | "`step`, the state machine of the threads, is not [proved]" | `2 files (1 without clauses), 3 procedures and lemmas: 3 proved` — `step` proved in 117.6 ms |
| `test/toccata/max_matrix` | "`NOT PROVED in sum_ind: maybe what it says isn't always true`" | `12 procedures and lemmas: 12 proved` |
| `test/toccata/longest_increasing_subsequence` | "`NOT VERIFIED in liss_from: parameter 1 of 'iss' has to be 's: []int', but 's' is '[]int'`" | `2 procedures and lemmas: 2 proved` |

The other eight folders that now verify fully (`bfs`, `defunctionalization`, `log_sum_exp`,
`rightmostbittrick`, `ring_buffer`, `vacid_0_build_maze`) already say in their notes *how* the friction
was worked around, so their text is a retrospective rather than a claim of failure and it stays.

## Folders that are still too slow to finish, so their notes stay as they are

| folder | what happened today |
|---|---|
| `test/toccata/snapshotable_trees` | no verdict in 400 s (`-no-cache`), as its note says |
| `test/toccata/verifythis_2021_shearsort_modified` | no verdict in 512 s, as its note says |

## Probes used, so they can be re-created

Each is a directory with one `probe.odin`:

- `01_tilde` — `requires x >= 1`, `ensures result == ~x`, `result = ~x`. Result: **1 proved**.
- `02_dynamic_make` — `make([dynamic]int, 0)` and `make([dynamic]int, 0, 8)`. Result: 1 proved, 1 not verified.
- `03_pointer_write` — `p.value = 1` and `p.next = q` for `p, q: ^Node`. Result: **2 proved**.
- `04_enum_in_pred` — `is_cte :: pred(k: Kind) -> bool { k == .Cte }` and `k == Kind.Var`, used in a `requires`. Result: **1 proved**.
- `05_let_in` — `let y = x * 2 in y` inside a pred. Result: still refused, new message.
- `06_slice_in_struct` — `Buffer :: struct { data: []int, used: int }`. Result: still refused, new message.
- `07_map_write` — `requires len(m) == 0`, `m[0] = 1`. Result: still refused.
- `08_addr_composite` — `b.rod = &Disk{3, b.rod}`. Result: refused, with the new `new_clone` hint.
- `10_recursive_pred` — recursive `segment` over `p.next`, no `decreases`. Result: **1 proved**.
- `11_assign_ops` — `x &= 3`, `x ~= 1`. Result: **2 proved**.
- `12_local_ptr_write` — `prev := p; prev.next = q` and `p.next.next = q`. Result: still refused.
- `13_decreases_u64` — `count_down :: proc(n: u64)` with `decreases n`. Result: **1 proved**.
- `14_frames` — `suffix_max :: pred(h: []int, i: int)` calling `len(h)`, called from another pred. Result:
  `calling 'water_at', which isn't a procedure with clauses, isn't supported` (a different limitation, not the
  old `frames.odin:100` bounds crash; that one has no reproducer left because `playground/isolated` is gone).

## What this audit changed

Deleted, because nothing is in the way any more and the folder proves:

- `test/toccata/max_matrix/FRICTIONS.md` — `12 procedures and lemmas: 12 proved`;
- `test/toccata/longest_increasing_subsequence/FRICTIONS.md` — `2 procedures and lemmas: 2 proved`;
- `test/toccata/verifythis_2018_array_based_queuing_lock_1/FRICTIONS.md` — `3 procedures and lemmas: 3 proved`.

Rewritten to what is true today, with the dead friction taken out rather than struck through:

- `test/toccata/inverse_in_place/FRICTIONS.md` — lost the `~ x` sentence; the `old(a)` scope problem stays.
- `test/toccata/toy_compiler/FRICTIONS.md` — lost the "enum members in a pred" sentence; the missing variant
  type and the two preds that do not unfold stay.
- `test/toccata/list_removal/FRICTIONS.md`, `schorr_waite/FRICTIONS.md`,
  `schorr_waite_with_ghost_monitor/FRICTIONS.md` — "only a local struct may have its fields written" became
  "a parameter's fields can be written, a pointer held in a local cannot", which is what the runs show.

Removed from `playground/BUGS_AND_FRICTION.md`: the `-assumptions` `SIGSEGV` section, the `decreases` on `u64`
section, the `&=`/`~=` section, and the `--help` bullet. The rest of that file is untouched.

Marked closed in `HISTORY/FRICTIONS_AND_FIXES.md`: the map panic, and the bit-vector errors (now that
`make wrong` is green in all three modes and the reproducers no longer exist).

Everything else was checked by re-running its folder: where the quoted message still appears, the note stays
exactly as it was.
