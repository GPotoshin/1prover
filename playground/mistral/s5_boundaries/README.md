# Boundary examples for the self-check walls, asked for in C-041

Isolating examples for the two walls Astra asked about in C-041: recursive slice
elements (the wall behind `is_polymorphic`) and iteration over an arbitrary fixed
global (the wall behind `answers_of`). Each procedure isolates one construct, so a
verdict names the construct and not a mixture. Run everything with:

```sh
python3 playground/mistral/s5_boundaries/check.py ./odin-prover
```

The script runs the package in real Odin first (the asserts in `main`), then compares
every verifier verdict and diagnostic against the tables below. Verdicts are from the
09:28 binary of 28 December 2026; the engine moves, so re-run before quoting them.

## Recursive slice elements (the `is_polymorphic` wall)

| example | verdict | what it isolates |
|---|---|---|
| `sum_children` | not verified | Iterating a slice field whose elements are the record itself: the record loads as a view with only the slice's **length**; reading elements is refused — "reading elements of 'children' when only its length is available isn't supported". |
| `count_all` | not verified | The same wall behind recursion over those elements. |
| `depth` | not proved | A pointer-to-self field **reads** fine — the recursion executes — but the proof stops at termination: the recursive call has no `decreases` measure ("maybe the return breaks 'ensures result >= 1'"). Pointer walks need a measure, as `gcd` has. |
| `is_poly_no_poison` | not verified | A record with **both** a slice-to-self and a pointer-to-self field fails to load at all, naming the slice field: "'NamedNoPoison', because it has the field 'arguments' of a type that can't be in a struct (like a slice)". Each self-reference **alone** loads (`Node`, `Link` above), so the combination is what kills the load. |
| `is_poly_like` | not verified | The same shape plus a poison field (`^Poison`, whose pointee has a string-keyed map). The load fails identically, naming `arguments` — so the poison field is **not** what kills it; the two self-references are. This is the full `is_polymorphic` shape. |

## Iteration over a fixed global (the `answers_of` wall)

`LIMITS` stays **mutable** throughout, as C-041 asks: `bump()` changes it at runtime,
and `main` asserts the reads change with it. The initial values justify nothing about
what a loop reads later.

| example | verdict | what it isolates |
|---|---|---|
| `sum_mutable` | not verified | Iterating a mutable global fixed array — the `answers_of` shape (`for limit, i in LIMITS`): "'LIMITS', which isn't a parameter or a local variable, isn't supported". The clause `ensures result == 1200` states what the initial values would justify; the refusal is the sound answer, because `bump()` makes it false at runtime. |
| `sum_constant` | not verified | Even an **immutable constant** global cannot be iterated (F6 on the task board is still free). |
| `sum_rodata` | not verified | Even an `@(rodata)` table cannot be **iterated**. Indexed reads of a rodata table do prove (the `middle` guard reads `names[k]` inside an enum-range loop). |
| `len_mutable` | proved | `len()` of a mutable global works — the `output_for` shape (`kind * len(LIMITS) + limit`). |
| `first_mutable` | not verified | A single indexed read of a mutable global is refused (the `mutable_table` guard shape, here with an int index). Runtime: after `bump()` the read returns 999, not 30. |

## Files

- `recursive.odin` — the `is_polymorphic` ladder (`Node`, `Link`, `Poison`, `Named`,
  `NamedNoPoison` and their procedures).
- `globals.odin` — the `answers_of` ladder (`LIMITS`, `CONST_LIMITS`, `RO_LIMITS`,
  the procedures and `main` with the runtime asserts).
- `check.py` — runs `odin run` on the package, then compares every verdict and
  diagnostic through `-json`, the way `review/check_mistral_guards.py` does.
