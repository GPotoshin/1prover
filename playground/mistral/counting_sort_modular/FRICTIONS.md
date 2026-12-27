# What was in the way

Modular built-in `count_equal` proof of [counting_sort](https://toccata.gitlabpages.inria.fr/toccata/gallery/counting_sort.en.html),
mirror source: https://github.com/kit-ty-kate/why3/blob/master/examples/counting_sort.mlw. All elements are known to be in 0..<k, so the
algorithm counts how often each value occurs and then writes each value as often as it was counted.

**What this version is.** The independent reviewer's modular `count_equal` strategy, implemented in a new folder. The proof is split into
three pieces, each with built-in `count_equal` at its interface: `count_into` (the counting loop), `emit_counts` (the in-place write loop),
`emit_counts_out` (the out-of-place write loop), and loop-free public wrappers (`in_place_counting_sort`, `counting_sort`) that apply the
`counts_give_permutation` bridge. No recursive `count` pred is carried through any helper interface.

**Result: both generic contracts proved in the normal run.** All 11 procedures and lemmas proved in **7.31 s** for 217 lines
(17.4 s/1000 LOC) via `ODIN_PROVER=playground/mistral/odin-prover-f2 sh playground/opus_codex/try.sh playground/mistral/counting_sort_modular`.
This includes the full in-place contract (`requires 0 < k && k_values(a,k)`, `ensures is_sorted(a) && is_permutation(old(a),a)`) and the
full out-of-place contract (`requires 0 < k && k_values(a,k) && len(a)==len(b) && is_disjoint(a,b)`,
`ensures is_sorted(b) && is_permutation(a,b)`). The `-without:examples,lemmas` run exceeds try.sh's 60 s limit (see "Strict-mode
limitation" below); integration into `test/` is therefore not attempted.

## Structure

### Helper pred and lemmas (all in one `/* @Verif */` block)

- `k_values(a, k)` — all elements of `a` are in `0..<k`.
- `count_below(a, v, n)` — recursive pred counting how many of the first `n` elements of `a` are `< v`. **Used only inside
  `emit_counts`/`emit_counts_out` loop invariants to track the write position `j`; never appears at any helper interface.**
- `count_below_le` — `count_below(a, v, n) <= n`. Proved by induction on `n`.
- `count_below_all` — if all first `n` elements are `< v`, then `count_below(a, v, n) == n`. Proved by induction on `n`.
- `count_below_none` — if no first `n` element is `< v`, then `count_below(a, v, n) == 0`. Proved by induction on `n`.
- `count_below_step` — `count_below(a, v+1, n) == count_below(a, v, n) + count_equal(a, v, 0, n)`, with `requires v < max(int)`
  to prevent `v+1` overflow. Proved by induction on `n`, using the built-in "one element more" `count_equal` fact.
- `count_equal_write` — `count_equal(with_element(a, j, v), f, 0, j+1) == count_equal(a, f, 0, j) + (1 if v == f else 0)`,
  with `requires 0 <= j && j < len(a)`. Proved from the built-in "one element is set" + "two parts" + "one element more" facts.
  This lemma is the key that makes the inner-loop `count_equal` invariant step provable.
- `counts_give_permutation` — the bridge: `len(a) == len(b)` + `k_values(a,k)` + `k_values(b,k)` +
  `forall f in 0..<k :: count_equal(a, f, 0, len(a)) == count_equal(b, f, 0, len(b))` implies `is_permutation(a, b)`.
  Proved in **11.5 ms** from the built-in permutation fact in `built_in_facts.odin` (COUNT_FACTS).

### Procedures

- `count_into(a, c, k)` — counting loop. Interface uses `count_equal` only.
  `requires 0 < k && k_values(a,k) && len(c)==k && is_disjoint(a,c)` + `forall f in 0..<k :: c[f] == 0`.
  `ensures forall f in 0..<k :: c[f] == count_equal(a, f, 0, len(a))`.
  Single invariant: `forall f in 0..<k :: c[f] == count_equal(a, f, 0, i)`. Proved in **31.1 ms**.

- `emit_counts(a, c, k)` — in-place write loop. Interface uses `count_equal` only.
  `requires 0 < k && k_values(a,k) && len(c)==k && is_disjoint(a,c)` + `forall f in 0..<k :: c[f] == count_equal(a, f, 0, len(a))`.
  `ensures is_sorted(a)` + `k_values(a,k)` + `forall f in 0..<k :: count_equal(a, f, 0, len(a)) == count_equal(old(a), f, 0, len(a))`.
  Proved in **4.15 s**.

- `in_place_counting_sort(a, k)` — loop-free wrapper: `count_into` then `emit_counts`. The bridge `counts_give_permutation`
  is applied automatically by odin-prover at the return. Proved in **30.4 ms**.

- `emit_counts_out(a, b, c, k)` — out-of-place write loop (writes into `b`, reads `a` and `c`).
  Same structure as `emit_counts` but with `b` as the output and `a` unchanged (no `old()` needed).
  Proved in **2.93 s**.

- `counting_sort(a, b, k)` — loop-free out-of-place wrapper. Proved in **32.9 ms**.

## Deviations from the reviewer's suggested invariants

The reviewer suggested separate `count_equal` clauses:
- Outer: `forall f in 0..<v :: count_equal(a, f, 0, j) == source_count(old(a), f)` and `forall f in v..<k :: count_equal(a, f, 0, j) == 0`.
- Inner: the same first clause, `count_equal(a, v, 0, j) == i`, and `forall f in v+1..<k :: count_equal(a, f, 0, j) == 0`.

These were tried first and **failed**: the inner clause `forall f in v+1..<k :: count_equal(a, f, 0, j) == 0` could not be proved
inductive (4.03 s, "isn't kept by an iteration"). Z3 could not chain the built-in "one element is set" + "two parts" +
"one element more" facts across the store update for the quantified `f`.

**What works instead:** a single combined invariant per loop:
- Outer: `forall f in 0..<k :: count_equal(a, f, 0, j) == (c[f] if f < v else 0)`.
- Inner: `forall f in 0..<k :: count_equal(a, f, 0, j) == (c[f] if f < v else (i if f == v else 0))`.

Plus the `count_equal_write` lemma, which captures exactly the store-update relationship Z3 could not chain on its own.
With the lemma available, the combined invariant step proves.

**Why `count_below` is needed:** the built-in `count_equal` facts (in `built_in_facts.odin` COUNT_FACTS) have no way to sum
`count_equal` over values. Without a sum fact, neither the index bounds (`j < len(a)` at `a[j] = v`) nor the final length
(`j == len(a)`) can be proved from `count_equal` invariants alone. The `count_below` pred tracks `j` as
`count_below(old(a), v, len(a))` (outer) / `count_below(old(a), v, len(a)) + i` (inner), and `count_below_all` gives
`count_below(old(a), k, len(a)) == len(a)` at `v == k`. This pred appears only in internal loop invariants, never at any
helper interface — the interfaces use built-in `count_equal` exclusively, as the reviewer required.

## Attempt log (every command, timing, error)

All commands run from `/Users/giorno/projects/odin-prover` with `ODIN_PROVER=playground/mistral/odin-prover-f2`, `-jobs:2`, `-no-cache`,
fresh `HOME` per run. Machine: Apple Silicon macOS. No other broad runs were active during the final measurements.

### Attempt 1: `count_into` alone, minimal
- Source: `k_values` pred + `count_into` with invariant `forall f in 0..<k :: c[f] == count_equal(a, f, 0, i)`.
- First run: `NOT VERIFIED` — "changing a slice without `requires is_disjoint(a, c)`".
- Added `is_disjoint(a, c)` + `forall f in 0..<k :: c[f] == 0` to requires.
- Result: **proved, 31.6 ms** (`-only:count_into`).

### Attempt 2: `counts_give_permutation` bridge alone
- Reconstructed from the built-in permutation fact in `built_in_facts.odin`.
- Result: **proved, 11.4 ms** (`-only:counts_give_permutation`).

### Attempt 3: `emit_counts` with reviewer's separate clauses (FAILED)
- Outer: `forall f in 0..<v :: count_equal(a, f, 0, j) == c[f]` + `forall f in v..<k :: count_equal(a, f, 0, j) == 0`.
- Inner: same first clause + `count_equal(a, v, 0, j) == i` + `forall f in v+1..<k :: count_equal(a, f, 0, j) == 0`.
- First run: `ff_old_a` undeclared (Odin code-gen error from `old(a)` in `requires`). Fixed by using `a` instead of `old(a)`
  in the `requires` clause (they are equal at procedure entry).
- Second run (35.87 s): index bounds at `a[j] = v` not proved (`j <= len(a)` but need `j < len(a)`);
  inner `forall f in v+1..<k` clause not kept (4.03 s); `assert(j == len(a))` not proved.
- **Stopped this approach.** The separate clauses are not provable with the built-in facts alone.

### Attempt 4: `count_below` helper lemmas in isolation
- Defined `count_below` (recursive on `n`) + `count_below_le`, `count_below_all`, `count_below_step`.
- First run: `count_below_step` **WRONG** — counterexample `a = [-9223372036854775807], v = 9223372036854775807, n = 1`.
  `v+1` overflows `max(int)`. Fixed by adding `requires v < max(int)`.
- Second run: all 3 lemmas **proved, 188.6 ms** total.
- Added `count_below_none` (for the `v=0` base case) and `count_equal_write` (for the store-update step).
- Result: all 5 lemmas **proved, 169.8 ms** total. `count_equal_write` proved in **8.8 ms**.

### Attempt 5: full `emit_counts` with combined invariant + `count_below` + helper lemmas
- Outer invariants: `j == count_below(old(a), v, len(a))`, `is_sorted(a, 0, j)`,
  `forall e in 0..<j :: 0 <= a[e] && a[e] < v`,
  `forall f in 0..<k :: count_equal(a, f, 0, j) == (c[f] if f < v else 0)`.
- Inner invariants: `j == count_below(old(a), v, len(a)) + i`, `is_sorted(a, 0, j)`,
  `forall e in 0..<j :: 0 <= a[e] && a[e] <= v`,
  `forall f in 0..<k :: count_equal(a, f, 0, j) == (c[f] if f < v else (i if f == v else 0))`.
- First run (108.64 s): `count_below(old(a), 0, len(a)) == 0` base case not proved (needed `count_below_none`);
  combined inner invariant not kept (1.19 s, before `count_equal_write` was added); 4 `dynamic_map_internal.odin` panics.
- After adding `count_below_none` and `count_equal_write`: **proved, 4.62 s** (`-only:emit_counts`).

### Attempt 6: full folder, in-place only
- All 9 procedures/lemmas **proved, 4.78 s** (127 lines).
- `try.sh`: normal run 9 proved in 4.59 s; `-without:examples,lemmas` **STOPPED after a minute**.

### Attempt 7: added out-of-place variant (`emit_counts_out` + `counting_sort`)
- `emit_counts_out` proved in **4.34 s** (`-only:emit_counts_out`).
- `counting_sort` proved (7 procedures with `-only:counting_sort`).
- Full folder: **11 proved, 7.51 s** (171 lines).

### Attempt 8 (final): expanded runtime harness, full try.sh
- `odin run` prints `ok` (original harness + 11 edge cases + 30 cross-checks against `slice.sort`).
- Normal odin-prover run: **11 proved, 7.31 s** (217 lines, 17.4 s/1000 LOC).
- `-without:examples,lemmas` run: **STOPPED after a minute** (60 s wall limit in try.sh).
- Summary: **11 right and proved, 0 false and not proved, right but not proved: none**.

## Strict-mode (`-without:examples,lemmas`) limitation

Under `-without:examples,lemmas`, odin-prover only uses lemmas that a `use` directive names (see `schemas.odin`:
"and lemmas: then only those are used that a 'use' names"). The helper lemmas (`count_below_le`, `count_below_all`,
`count_below_none`, `count_below_step`, `count_equal_write`, `counts_give_permutation`) are proved in strict mode too
(7 proved including `count_into`), but `emit_counts`, `emit_counts_out`, `in_place_counting_sort`, and `counting_sort`
cannot use them without explicit `use` directives, and fail/timeout.

A direct strict-mode run (not under try.sh's 60 s wall limit) completed in **42.65 s CPU time**: 7 proved
(the 6 helper lemmas + `count_into`), 4 not proved (`emit_counts` at 22.21 s, `emit_counts_out` at 20.24 s,
and the two wrappers which depend on them). The error for `emit_counts` was:
"maybe 'invariant j == count_below(old(a), v, len(a))' isn't kept by an iteration — it couldn't be tried: examples are
switched off."

The task instructions state: "Previous recursive-count bridge attempts, explicit `use` directives, and `k <= 4` all failed;
do not repeat those approaches." Adding `use` directives to make the helper lemmas available in strict mode was therefore
not attempted. **Integration into `test/` is not done** because the strict-mode run does not pass within 60 s.

## Verifier runtime friction observed

- Four `base/runtime/dynamic_map_internal.odin(380:4) panic: unable to insert into a map` lines appeared during one
  long diagnostic run (attempt 5, first run, 108.64 s). This is a known separate verifier issue recorded in
  `playground/mistral/AUDIT.md`. It did not occur in the final successful runs and was not used to justify any proof.
- The `ff_old_a` undeclared error (attempt 3) was caused by using `old(a)` in a `requires` clause. Using `a` instead
  (equal at entry) fixed it. `old(a)` in `ensures` and in loop invariants works correctly.

## What was NOT done

- No `use` directives (prohibited by task instructions as a previously-failed approach).
- No `k <= 4` bounding (prohibited).
- No recursive `count`/`numlt` preds at any helper interface (the reviewer's core requirement).
- No changes to `test/`, `playground/mistral/counting_sort_generic/`, `playground/mistral/toccata-next/`, the mailbox,
  or verifier sources.
- No git commits, checkouts, restores, stashes, resets, or cleans.
- No replacement of `./odin-prover`; used `playground/mistral/odin-prover-f2` throughout.

## Independent verification and hint follow-up

The main session independently reran the saved 217-line source under `quiet.sh`; output is in `independent_try_sh.log`. Runtime printed `ok`, normal odin-prover proved **11/11**, wall was **3.79 s for 217 lines = 17.4 s/1000 LOC**, and work was **7.34 s** on two processes. The strict `try.sh` round again printed **STOPPED after a minute**. Thus the normal generic result is independently reproduced, but this folder remains outside `test/`.

A normal `-hints` run (`hints.log`) proved all 11 and recommended removing five invariants: the `count_into` invariant and the inner `j`/`is_sorted` invariants in both write helpers. The hints run itself took **44.98 s wall**; that is hint-search overhead, not a proof-speed measurement.

Two variants preserve the original while testing those recommendations:

- `playground/mistral/counting_sort_min_fast/` removes only the four inner invariants and keeps `count_into`: **11/11 normal**, 213 lines, **3.74 s wall / 7.27 s work**, strict still stops. This is the best balanced result so far.
- `playground/mistral/counting_sort_min/` applies all five hints: **11/11 normal**, 210 lines, **3.93 s wall / 7.69 s work**, but `count_into` slows from about 31 ms to 222.8 ms. Its strict fresh-HOME run produced no verdict within 90 s, while a direct strict run with the normal HOME finished in 21.73 s with 7 proved and 4 not proved. The cause of this HOME-dependent diagnostic difference is open; see that folder's `FRICTIONS.md` and logs.

`playground/mistral/counting_sort_modular_wrong/` adds two intentionally false mutations. Normal odin-prover rejected both with counterexamples, and focused fresh-HOME strict runs also left both not proved. This is a limited soundness check, not a general verifier correctness claim. No `use` directives were added in any variant.

## Addendum: independent reproduction and `-hints` findings

Two log files in this folder were produced by an independent run against the same source after the proof was finished.

**`independent_try_sh.log`** — a full `try.sh` run I did not launch. Same result as mine: `odin run` prints `ok`,
**11 proved in 7.34 s** for 217 lines (17.4 s/1000 LOC), and the strict pass `STOPPED after a minute` with the summary
`11 right and proved, 0 false and not proved, right but not proved: none`. This independently reproduces the non-strict
result and the strict-mode limitation, so neither is an artifact of my invocation.

**`hints.log`** — a `-hints` run, 11 proved in 8.42 s. It reports five clauses the proofs do not need:

- `count_into`: `invariant forall f in 0..<k :: c[f] == count_equal(a, f, 0, i)`
- `emit_counts`: `invariant j == count_below(old(a), v, len(a)) + i`
- `emit_counts`: `invariant is_sorted(a, 0, j)`
- `emit_counts_out`: `invariant j == count_below(a, v, len(a)) + i`
- `emit_counts_out`: `invariant is_sorted(b, 0, j)`

They are left in place deliberately. `-hints` reports what a proof does not *need*, not what is *useful*: the task
required retaining the already-successful sortedness/bounds/length clauses, and removing them was not verified to keep
the timings or the strict-mode behaviour stable. A future cleanup could try dropping them one at a time with `-times`
and keep the change only if the non-strict proof stays within budget. The `count_into` invariant being redundant is
plausible — it is the ensures clause generalised to `i` — but it is also the only thing documenting how the loop works.
