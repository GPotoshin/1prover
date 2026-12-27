# What was in the way

Notes from porting [add_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/add_list.en.html): a list of integers
and floats, summed once recursively and once with a loop. Mirror source:
https://github.com/kit-ty-kate/why3/blob/master/examples/add_list.mlw. @RESULT@

## odin-prover result

Proved with `ODIN_PROVER=playground/mistral/odin-prover-f2 sh playground/opus_codex/try.sh playground/mistral/toccata-next/add_list`:
`sum_rec` proved (29.5 ms) and `sum_imp` proved (44.4 ms), "2 right and proved, 0 false and not proved, right but not
proved: none", also without examples and lemmas. `odin run` prints `add_list: all assertions hold`. odin-prover tags both
procedures "if no float is NaN or infinite", its standard caveat for any procedure that computes with f64; the claimed
`ensures` is about the integer sum only, which is proved.

## What was ported

- The Why3 type `or_integer_float = Integer int | Real real` as `Or_Integer_Float :: union { Integer, Floating }`, two
  structs wrapping `int` and `f64`, in a linked list `List`.
- The theory `SumList`'s `add_int` as the pred `add_int`, with `int_of` for what one element adds.
- The module `AddListRec` as `sum_rec` and the module `AddListImp` as `sum_imp`. The Why3 imperative version leaves its
  `while True` loop by raising a `Break` exception; here it is a plain loop over the list.
- The Why3 `main` with its asserts, and edge cases: the empty list, only integers, one element, exactly representable
  floats, and a list where the two ways give different float sums.

## Clauses and size

- 120 lines of Odin as ported (64 now that the example is in `examples.odin`), 5 handwritten clauses: 2 preds (`int_of`, `add_int`), 2 `ensures` (`si == add_int(l)` on each
  procedure) and 1 loop `invariant` (`si + add_int(ll) == add_int(l)` on `sum_imp`). `sum_rec` needs no invariant;
  odin-prover proves it by induction over the list.
- Why3 has 2 functions, 2 procedures with a `returns`, 2 loop invariants, 2 variants and 4 asserts.

## What is not the same

- **The float sum is not claimed formally.** Why3 sums exact reals, where `3.3 + 1.4 = 4.7`, and claims
  `returns { si, sf -> si = add_int l /\ sf = add_real l }`. Odin's f64 rounds, so `3.3 + 1.4` is `4.699999999999999`,
  and the recursive and the loop version can even differ (on `[1.0, 1e16, -1e16]` they give `1.0` and `0.0`). So Why3's
  exact-real equality `sf = add_real l` is false for Odin f64 and is not claimed, and neither is an error bound: a first
  version claimed `abs(sf - add_real(l)) <= (count(l) - 1) * EPS * add_abs(l)` with exact-`Real` preds
  (`real_of`/`add_real`/`abs_of`/`add_abs`/`count`), but odin-prover rejects it, saying a pred about exact real numbers is
  something no program can calculate exactly, and that contract also blocked the integer proof. So the float sum is only
  tested at run time in `main`, not claimed in any clause. Why3 exact-real equality and error bounds are not formally
  claimed for Odin f64 here.
- **The integer sum is claimed exactly** (`si == add_int(l)` on both procedures), because wrapping int addition is
  associative, so the pred and both versions agree even where an int overflows. This needed one written loop invariant
  on `sum_imp`, `si + add_int(ll) == add_int(l)`; odin-prover did not guess it.

## What remains unsupported

- Exact-`Real` preds over the list (`add_real`, `add_abs`) and any float error-bound or exact-real `ensures` on the f64
  sum. This is a deliberate omission, not a hidden failed check: the runtime f64 tests in `main` still check the float
  sum (with an epsilon where rounding occurs, and exactly where the floats are representable).
- Nothing else: the union `switch` inside the pred `int_of` and the induction over the list are both proved here.

- **`examples.odin`**: the runnable check (`main` and the helpers only it needs) lives in `examples.odin`, so `add_list.odin` is the port and its clauses only. `odin run test/toccata/add_list` exits 0 and `odin check` sees nothing but the verified code.
