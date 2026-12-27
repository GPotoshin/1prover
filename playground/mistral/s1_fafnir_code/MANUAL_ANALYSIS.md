# Manual analysis: the 4 unverifiable procedures

These procedures cannot be checked by odin-prover (NOT VERIFIED). This document
records a manual code review for bugs the prover cannot catch.

## 1. `limits_of` (numbers.odin:20-29)

```odin
limits_of :: proc(type: ^Type) -> Interval {
	if type.kind == .Int do switch type.range {
	case .Int:  return {i128(min(i64)), i128(max(i64))}
	case .Nat, .Stored_Nat: return {0, max(i128)}
	case .Zahl: return ANYTHING
	}
	if type.length == 128 do return {min(i128) if type.is_signed else 0, max(i128)}
	if type.is_signed do return {-1 << uint(type.length - 1), 1 << uint(type.length - 1) - 1}
	return {0, 1 << uint(type.length) - 1}
}
```

### Finding: No `.kind` guard before accessing `type.length`

The function only checks `type.kind == .Int` at the top. For **all other kinds**
(`.Bool`, `.String`, `.Record`, `.Enum`, `.Slice`, `.Array`, `.Map`, `.Union`,
`.Pointer`, `.Procedure`, `.Bit_Set`, `.Real`), it falls through to access
`type.length` and `type.is_signed`.

For a `.Bool` type, `length` is 0 (zero value of the struct field). The function
returns `{0, 1 << uint(0) - 1}` = `{0, 0}`. This says a `bool` can only be 0,
but `true` is 1 in Odin.

### Impact assessment: LOW (callers guard)

- `fits_type` (values.odin:487) guards with `has_numbers(type)` before calling
- `min`/`max` builtin (values.odin:386) checks `type.kind == .Int || type.kind == .Sized`
- `interval_of` (numbers.odin:76) calls `limits_of(value.type)` **without guard**,
  but its callers (`calculate`, `with_interval`) are only reached for numeric
  operations (verified by tracing `binary` in values.odin:600-640)

The guard is implicit in the call graph, not explicit in the function. A future
caller that passes a non-numeric type would get silently wrong results.

### Recommendation

Add an explicit guard: return `ANYTHING` for non-numeric kinds, or add a
`type.kind == .Sized` check before accessing `type.length`.

---

## 2. `product_of` (numbers.odin:41-50)

```odin
product_of :: proc(x, y: Interval) -> Interval {
	product := Interval{max(i128), min(i128)}
	for m in ([2]i128{x.low, x.high}) do for n in ([2]i128{y.low, y.high}) {
		corner, too_big := intrinsics.overflow_mul(m, n)
		is_known := m != min(i128) && m != max(i128) && n != min(i128) && n != max(i128)
		if too_big || !is_known do return ANYTHING
		product = union_of(product, {corner, corner})
	}
	return product
}
```

### Finding: Zero times infinity returns ANYTHING instead of {0,0}

`product_of({0,0}, ANYTHING)` returns `ANYTHING` because one endpoint of
`ANYTHING` is `min(i128)` (a sentinel), making `is_known` false. But
mathematically, `0 * anything = 0`, so the result should be `{0,0}`.

### Impact assessment: LOW (conservative, not unsound)

Returning `ANYTHING` when the true result is `{0,0}` is **over-approximation**.
The prover has more uncertainty than necessary, which means it might miss proofs
but will never prove something false. This is safe but imprecise.

### Recommendation

Add a special case: if either interval is exactly `{0,0}`, return `{0,0}`
before the corner loop.

---

## 3. `is_bits` (types.odin:136)

```odin
is_bits :: proc(type: ^Type) -> bool {
	return type.kind == .Bit_Set || type.kind == .Sized && (verifier.has_bits || type.length == 128)
}
```

### Finding: Result depends on global `verifier.has_bits`

When `verifier.has_bits` is true, **all** `.Sized` types are considered bits,
regardless of their actual length. This means `is_bits(type_of_sized(8))`
returns different results depending on global state.

### Impact assessment: INTENTIONAL (documented)

The KERNEL-2026-12-27.md document states: "Use cheap word facts. Track
unconditional unsigned bounds through extension, multiplication, constant
logical shifts and narrowing." The `verifier.has_bits` flag enables bit-vector
mode for all sized types. This is a deliberate design decision.

### Recommendation

None — this is intentional. But callers should be aware that `is_bits` is not
a pure function of its argument.

---

## 4. `has_numbers` (types.odin:137)

```odin
has_numbers :: proc(type: ^Type) -> bool {
	return type.kind == .Int || type.kind == .Sized && !is_bits(type)
}
```

### Finding: Inherits `is_bits` global state dependency

Since `has_numbers` calls `is_bits`, it also depends on `verifier.has_bits`.
When `verifier.has_bits` is true, `has_numbers(.Sized)` is false for ALL sized
types — no sized type "has numbers" in bit-vector mode.

### Impact assessment: INTENTIONAL (same as is_bits)

Same design decision as `is_bits`. In bit-vector mode, sized types are treated
as bit vectors, not numbers.

### Recommendation

None — intentional. But the transitive dependency on global state through
`is_bits` is worth documenting.

---

## Summary

| Procedure | Finding | Severity | Soundness risk |
|---|---|---|---|
| `limits_of` | No `.kind` guard before `type.length` access | Low (callers guard implicitly) | None currently, but fragile |
| `product_of` | `0 * ANYTHING` returns `ANYTHING` | Low (conservative) | None (over-approximation) |
| `is_bits` | Depends on global `verifier.has_bits` | Intentional | None |
| `has_numbers` | Inherits `is_bits` global dependency | Intentional | None |

**No soundness bugs found in manual review.** The two genuine findings
(`limits_of` missing guard, `product_of` zero handling) are robustness and
precision issues, not unsoundness.
