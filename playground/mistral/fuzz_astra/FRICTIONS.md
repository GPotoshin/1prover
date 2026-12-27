# Fuzz results: Astra's changes (22:52-23:00)

Fuzzed the new build with 28 clauses (14 true, 14 false) targeting
`word_order.odin` (new BV→int relaxation) and other modified files.

## Results: 2 proved, 12 wrong, 0 false clauses proved

**No soundness bugs.** Every false clause was correctly refuted with a
concrete counterexample.

## True clauses proved (2)

| Procedure | Clause | Result |
|---|---|---|
| `i8_to_i16` | `result >= -128 && result <= 127` | PROVED — widening correctly bounded |
| `widen_u8_to_u64` | `result == x` | PROVED — identity conversion |

## False clauses refuted (12)

| Procedure | False claim | Counterexample |
|---|---|---|
| `i128_add` | `result >= a && result >= b` | `a=0, b=-1` → `-1` |
| `i128_sub` | `result <= a` | `a=min(i128), b=1` → `max(i128)` (underflow wrap) |
| `i128_mul` | `a>0 && b>0 ==> result>0` | `a=2, b=max(i128)-1` → `-4` (overflow wrap) |
| `u128_inc` | `result > x` | `x=max(u128)` → `0` (wrap) |
| `i128_inc` | `result > x` | `x=max(i128)` → `min(i128)` (wrap) |
| `u8_to_u16` | `result == 256` | `x=0` → `0` |
| `shift_left` | `n>0 ==> result>x` | `x=0, n=1` → `0` |
| `narrow_u16_to_u8` | `result == x` | `x=32767` → `255` (truncation) |
| `factorial` | `result % 2 == 0` | `n=0` → `1` |
| `complex_expr` | `result >= 0` | `a=1, b=0, c=0` → `-1` |
| `complex_expr` | (division by zero) | `a=1, b=-1, c=0` → div by zero |
| `i128_negate` | `result != x` | `x=0` → `0` |
| `i128_abs` | `result >= 0` | `x=min(i128)` → `min(i128)` (negation overflow!) |
| `i128_abs` | `result == x` | `x=-1` → `1` |

## Notable finding: `i128_abs(min(i128))` overflow

The prover discovered that `i128_abs(min(i128))` returns `min(i128)` — a
**negative** value — because `-min(i128)` overflows back to `min(i128)` in
two's complement. The prover correctly identified this:

```
'-x' on line 83 overflows there: -(-170141183460469231731687303715884105728)
is -170141183460469231731687303715884105728
```

This is a real edge case in two's complement arithmetic that the prover
handles correctly.

## Word order relaxation assessment

The new `word_order.odin` (BV→int relaxation for Z3) was exercised through
i128 arithmetic tests. The relaxation correctly:
- Handles overflow wraps (add, sub, mul)
- Handles signed/unsigned boundary crossings
- Does NOT prove false things about overflowed results

The soundness rule ("only UNSAT on relaxed implies UNSAT on original") appears
to hold — no false clause was proved.
