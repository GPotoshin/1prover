# What was in the way

Notes from porting [assigning_meanings_to_programs](https://toccata.gitlabpages.inria.fr/toccata/gallery/assigning_meanings_to_programs.en.html):
two proofs from Floyd's "Assigning Meanings to Programs" (1967), the sum of an array and division by repeated
subtraction. Mirror source:
https://github.com/kit-ty-kate/why3/blob/master/examples/assigning_meanings_to_programs.mlw. @RESULT@

## odin-prover result

Proved with `ODIN_PROVER=playground/mistral/odin-prover-f2 sh playground/opus_codex/try.sh playground/mistral/toccata-next/assigning_meanings_to_programs`:
`sum` proved (63.7 ms) and `division` proved (484.0 ms), "2 right and proved, 0 false and not proved, right but not
proved: none", also without examples and lemmas. `odin run` prints
`assigning_meanings_to_programs: all assertions hold`.

## What was ported

- The module `Sum` as `sum`: the sum a[1] + ... + a[n]. Floyd counts from 1 and the Why3 source keeps that, so the loop
  reads a[1] to a[n] and never a[0]; the `requires 0 <= n && n < len(a)` is the Why3 `0 <= n < a.length`.
- The module `Division` as `division`: quotient and remainder by subtracting y again and again. This is the same
  algorithm as the `hoare` procedure in `test/toccata/division`, and it is proved here with no written invariant.
- The Why3 `sum a 1 (n+1)` from `array.ArraySum` as the pred `sum_range(a, lo, hi)`, the sum a[lo] + ... + a[hi - 1].
- A `main` with runtime asserts: concrete sums and divisions, and edge cases (n = 0, x = 0, x < y, an exact multiple,
  y = 1).

## Clauses and size

- 64 lines of Odin as ported (36 now that the example is in `examples.odin`), 6 handwritten clauses: 1 pred (`sum_range`), 2 `requires`, 2 `ensures`, and 1 loop `invariant` on
  `sum`. `division` needs no written invariant; odin-prover guesses it.
- Why3 has 2 `requires`, 2 `ensures`/`returns`, 2 loop invariants and 2 variants.

## What is not the same

- **One loop invariant had to be written, on `sum`.** Why3 writes `invariant { 1 <= !i <= n+1 /\ !s = sum a 1 !i }`.
  odin-prover did not guess it. The sum relation `s == sum_range(a, 1, i)` alone was not enough: at the return odin-prover could
  not connect the loop exit to `n + 1`. The bounds `1 <= i && i <= n + 1` are what let it conclude `i == n + 1` at the
  exit (the loop condition gives `i > n`) and keep `sum_range`'s index in bounds. The written invariant is therefore
  `1 <= i && i <= n + 1 && s == sum_range(a, 1, i)`, the same as Why3's.
- Both procedures calculate with `int`, which wraps, and the preds calculate with `int` too, so they overflow exactly
  when the code does; wrapping addition is associative, so the ensures hold even where an int overflows. `division`
  cannot overflow at all: with `0 <= x` and `0 < y` it is `q * y <= x` throughout.

## What remains unsupported

- Nothing is left unproved. The 1-based indexing and the recursive pred `sum_range` over a slice are both proved here.

- **`examples.odin`**: the runnable check (`main` and the helpers only it needs) lives in `examples.odin`, so `assigning_meanings_to_programs.odin` is the port and its clauses only. `odin run test/toccata/assigning_meanings_to_programs` exits 0 and `odin check` sees nothing but the verified code.
