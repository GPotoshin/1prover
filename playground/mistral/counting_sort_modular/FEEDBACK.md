# odin-prover feedback from a hard proof

Written 2026-12-26 by the worker that produced `playground/mistral/counting_sort_modular/` (generic counting sort, modular
built-in `count_equal` strategy). Everything below was hit while proving two real procedures to full contracts, not
synthesised. Intended for whoever works on odin-prover next.

Verifier used: `playground/mistral/odin-prover-f2` (never `./odin-prover`). All runs: `-jobs:2 -no-cache`, fresh `HOME`.
Machine: Apple Silicon macOS, otherwise mostly idle.

**What the proof had to do.** `in_place_counting_sort(a, k)` with `requires 0 < k && k_values(a,k)` and
`ensures is_sorted(a) && is_permutation(old(a), a)`, plus the out-of-place `counting_sort(a, b, k)`. Result: 11/11 proved
in 7.31 s for 217 lines. So this is not a complaint that odin-prover cannot do it — it is a list of the places where it cost
more than it should have.

Items are ordered by how much they would have changed this session.

---

## 1. There is no total-count fact for `count_equal` (biggest single cost)

**Kind:** missing theory. **Severity:** high. **Would have removed ~5 of my 11 declarations.**

`built_in_facts.odin`'s `COUNT_FACTS` gives bounds, one-more-at-either-end, one-element-set, `same`-equality and
split-a-range. It has no way to say *the counts over all values add up to the length of the range*, which is the fact
that turns per-value `count_equal` information into a statement about `j`.

Consequence: from `forall f in 0..<k :: count_equal(a, f, 0, j) == c[f]` and
`forall f in 0..<k :: c[f] == count_equal(old(a), f, 0, len(a))` you cannot derive `j == len(a)`, and you cannot derive
`j < len(a)` for the store `a[j] = v`. Both are needed in any counting or bucketing proof. In my case:

- index bound at `a[j] = v` failed at **35.87 s** with *"maybe an index of 'a' is out of bounds"*, with `j <= len(a)`
  in context and no way to sharpen it;
- the final `assert(j == len(a))` failed outright.

I worked around it with a recursive pred `count_below(a, v, n)` (count of elements `< v`) plus four lemmas
(`count_below_le`, `count_below_all`, `count_below_none`, `count_below_step`), all of which exist only to recover this
one missing axiom. That is precisely the "carry a recursive count through the proof" shape the modular strategy was
supposed to eliminate.

**Suggested fix.** One axiom, in the shape Z3 can actually use:

```
; the elements of x[l..u) all lie in 0..<k, so the counts over 0..<k use up the range
(assert (forall ((x Arr) (k Int) (l Int) (u Int)) (! 
    (=> (and (<= l u)
             (forall ((i Int)) (=> (and (<= l i) (< i u)) (and (<= 0 (select x i)) (< (select x i) k)))))
        (= (sum_over_values x 0 k l u) (- u l)))
    :pattern ((sum_over_values x 0 k l u)))))
```

or, if introducing a `sum_over_values` helper is unattractive, the two consequences that are actually needed:

```
; if no element outside 0..<k occurs, the counts are exactly the length
(=> (and (<= l u) (forall i in [l,u) :: 0 <= x[i] < k) (sum ...) = u - l)
```

Even a weaker pair would help: `j <= len` plus *"if `forall f :: count_equal(a,f,0,j) == count_equal(b,f,0,len)` and both
are k-valued then `j == len`"* would let counting proofs finish. Please make sure it triggers when the goal is
`j == len(a)`, because that is where it is needed, and give it a `:pattern` on `count_equal` so it does not fire
everywhere.

---

## 2. The store-update step for `count_equal` should be automatic

**Kind:** missing automation. **Severity:** high. **Cheap to add: proved in 8.8 ms standalone.**

The three facts needed to step a `count_equal` invariant across `a[j] = v` are all already in `COUNT_FACTS`
(one-element-set, two-parts, one-more-at-either-end). Z3 would not chain them inside the loop, and the inner invariant
*"isn't kept by an iteration"* — at 4.03 s with the reviewer's separate clauses, and 1.19 s with a combined clause
before I added help.

This lemma closes it, and proved standalone in **8.8 ms**:

```
count_equal_write :: lemma(a: []int, j, v, f: int) {
	requires 0 <= j && j < len(a)
	ensures count_equal(with_element(a, j, v), f, 0, j + 1) == count_equal(a, f, 0, j) + (1 if v == f else 0)
}
```

With it in scope, the same invariant step that failed goes through unchanged.

**Suggested fix.** Emit this as an automatic lemma whenever a `count_equal` term meets a `store` at the range end — the
same way other auto-lemmas are generated. It is generic in `a, j, v, f`, so it can be cached once per element type. An
`is_permutation`-over-`store` companion would probably pay off the same way for in-place permutation proofs.

Note the asymmetry this exposed: odin-prover has `copied`-store facts for the copy idiom, and a single-element `store` fact,
but nothing that composes them into "the chunk `[0, j+1)` after writing `v` at `j`". That composition is the missing
rung.

---

## 3. `old(a)` inside a quantified `ensures` generates an undeclared `ff_old_a`

**Kind:** bug (code generation). **Severity:** high — it is a verifier crash path, not a proof failure.

**Minimal repro (verified, 2.24 s):**

```odin
package ff_old_repro

// @Verif requires 0 < k && is_disjoint(a, c) && forall f in 0..<k :: c[f] == count_equal(old(a), f, 0, len(a))
// @Verif ensures forall f in 0..<k :: count_equal(a, f, 0, len(a)) == count_equal(old(a), f, 0, len(a))
touch :: proc(a, c: []int, k: int) {
	j := 0
	/* @Verif
	invariant j <= len(a)
	*/
	for i in 0..<len(a) {
		a[j] = 0
		j += 1
	}
	assert(j == len(a))
}
```

Output:

```
x.odin:15: NOT PROVED in touch: maybe the return breaks 'ensures forall f in 0..<k :: count_equal(a, f, 0, len(a)) == count_equal(old(a), f, 0, len(a))'
  it couldn't be tried: Odin says: Undeclared name: ff_old_a
```

**Narrowing I did, so you do not have to:** it needs all three of (a) `old(a)` under a `forall` in `ensures`,
(b) the procedure writing `a`, (c) a loop. A plain `old(a)` in `ensures` (`ensures len(a) == len(old(a))`) proves fine;
`old(a)` in `requires` is also fine. So the trigger is the quantified `ensures` case specifically, which is exactly the
shape every permutation contract takes (`ensures forall f :: count_equal(a,f,0,len) == count_equal(old(a),f,0,len)`).

The practical damage: the diagnostic points at a failed proof, so the user debugs their clauses. I lost a rewrite cycle to
it and ended up avoiding `old()` in that position by rewriting the interface.

---

## 4. `-without:examples,lemmas` silently changes what a proof means

**Kind:** UX / trust. **Severity:** high. **Would have caught a real gap in my work.**

From `schemas.odin`: *"and lemmas: then only those are used that a 'use' names"*. So strict mode does not merely remove
*examples*, it also makes every lemma that no `use` names unavailable — including lemmas in the same file that were just
proved.

My folder reads **11/11 proved in 7.31 s** in the normal run and **7 proved, 4 not proved** under
`-without:examples,lemmas` (direct run, 42.65 s CPU: `emit_counts` 22.21 s, `emit_counts_out` 20.24 s, both wrappers
unproved because they depend on them). Nothing in the normal-run output hints at that. Under `try.sh`'s 60 s wall clock
the strict pass reports `STOPPED after a minute` and the summary line still counts the normal-run proofs, so a green
summary does not mean what it looks like.

**Suggested fix (any one of these):**
- print `depends on lemmas: count_below_step, count_equal_write, …` next to each proved procedure in the normal run;
- or auto-`use` lemmas from the same file, and reserve the gate for imported ones;
- or, in strict mode, report `N proved normally, M without lemmas` on one line, so a 11→7 drop is impossible to miss.

The first is cheapest and would have told me immediately that my "done" was not done.

---

## 5. Long diagnostic runs panic in the map implementation

**Kind:** bug (verifier runtime). **Severity:** medium — does not invalidate proofs, does erode trust.

Each long run (roughly >100 s of work) printed this four or five times:

```
/usr/local/Paquets/odin-macos-arm64-nightly+2026-12-01/base/runtime/dynamic_map_internal.odin(380:4) panic: unable to insert into a map
```

Observed in the 108.64 s run of `emit_counts` at the time the inner invariant was failing. It did not appear in the final
successful runs, so it correlates with long searches / many failed candidates rather than with this proof in particular.
AUDIT.md records the same panic for other workers, so it is not local to me.

**Suggested fix.** Defensive growth or a checked insert at that site, and ideally a message naming which map key failed —
if it is the candidate/attempt cache, a silent failure there could also explain some unexpected "not proved" results.

(Separately, and only second-hand: AUDIT.md records ten `Error: bit-vector size must be greater than zero` lines in the
`-without:examples` full-suite round. I did not reproduce them and did not investigate.)

---

## 6. Small quality-of-life items

- **Quantifier instantiation over `forall f in a..<b` on `count_equal`.** The reviewer's clean separate clauses
  (`forall f in 0..<v`, `forall f in v..<k`, `forall f in v+1..<k`) all failed as invariants — the third could not be kept
  by an iteration at 4.03 s — while a single combined clause over `0..<k` with an `if`/`else` worked. Splitting a
  quantifier by range is the natural way to write these, so it would be worth understanding whether the trigger fails or
  the instantiation is just unlucky.
- **Name the conjunct.** *"'invariant forall f in v + 1..<k :: …' isn't kept by an iteration"* is good; *"1 more check of
  emit_counts isn't proved"* is not. Naming which clause and which direction (base case vs step) would cut diagnostic
  time a lot.
- **Say when a lemma is load-bearing.** In the normal run there is no way to tell whether `count_equal_write` was used or
  dead weight. `-hints` exists, but a per-procedure "used lemmas" line would make pruning and `use` decisions obvious.

---

## What already works well — please do not regress it

Recorded because these are the reasons the proof was possible at all:

1. **Counterexamples are the best feature.** My `count_below_step` was genuinely false — `v + 1` overflows at
   `v = max(int)` — and odin-prover produced `a = [-9223372036854775807], v = 9223372036854775807, n = 1` in about 3 s. I would
   have shipped that lemma. It also caught the `algo63` `random` overflow. This is a bug-finder, not just a checker.
2. **The built-in vocabulary is the right one.** `count_equal` / `is_permutation` / `is_sorted` / `is_disjoint` /
   `with_element` map directly onto sorting contracts, and `counts_give_permutation` proved in **11.5 ms** from the
   permutation fact in `COUNT_FACTS`. Do not shrink these fact sets.
3. **Automatic index, overflow, division and termination checks.** I wrote no bounds clause anywhere in
   `counting_sort.odin`, yet `a[j] = v` and `c[v] += 1` were checked, and initialising `c` to zero was caught by the
   verifier asking for the right `requires` rather than by me guessing.
4. **Honest reporting.** `not proved`, `WRONG … with a = […]`, `12 trusted`, `20 if they terminate` — a green line means
   something, and a gap is never hidden. Keep that over a higher proved-count.
5. **`is_disjoint` enforcement on writes.** The *"changing a slice without 'requires is_disjoint(a, c)'"* message is
   unsolicited safety that I would not have asked for, and it is right.

---

## Measurements, for calibration

| Run | Result | Time |
|---|---|---|
| `-only:count_into` | proved | 31.6 ms |
| `-only:counts_give_permutation` | proved | 11.4 ms |
| `count_equal_write` standalone | proved | 8.8 ms |
| `count_below_*` four lemmas | proved | 9–49 ms each |
| `-only:emit_counts` (final) | proved | 4.15–4.62 s |
| `-only:emit_counts_out` (final) | proved | 2.93–4.34 s |
| full folder, normal | **11/11 proved** | **7.31 s / 217 lines (17.4 s/1000)** |
| full folder, `-without:examples,lemmas` | 7 proved, 4 not proved | 42.65 s |
| separate-clause invariant attempt | failed | 4.03 s on the one clause |
| index bound before `count_below` | failed | 35.87 s |

Repro command for anything here:

```sh
cd /Users/giorno/projects/odin-prover
odin run playground/mistral/counting_sort_modular -thread-count:2
ODIN_PROVER=playground/mistral/odin-prover-f2 sh playground/opus_codex/try.sh playground/mistral/counting_sort_modular
```

The full attempt log for the proof itself, including every failed invariant and exact error, is in
`playground/mistral/counting_sort_modular/FRICTIONS.md`.

---

## If only two things get done

**Item 1 and item 3.** The total-count fact is the difference between a counting proof that keeps the built-in
`count_equal` interface the reviewer asked for, and one that drags a recursive pred back in. The `ff_old_a` bug is a
one-line codegen fix that currently corrupts the diagnostic for the single most common permutation-contract shape.

---

## Main-session verification update — item 3 narrowed

Independent three-way isolation reproduced `ff_old_a` only when quantified `old(a)` occurs in **both** `requires` and
`ensures`. `requires` alone proved in 289.5 ms; quantified `ensures` alone produced an ordinary false-postcondition
counterexample in 2.49 s; both together produced `Undeclared name: ff_old_a` in 2.01 s. All three passed
`odin check -no-entry-point`. Thus item 3's statement that quantified `ensures` alone is the specific trigger is too
broad. Exact sources, commands, counterexamples, and logs are in `playground/mistral/ff_old_isolation.md` and
`playground/mistral/ff_old_isolation.log`.
