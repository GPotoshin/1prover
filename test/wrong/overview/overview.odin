package wrong_overview

import "core:fmt"
import "core:slice"

// @Verif ensures result == 1
falls_through_wrong :: proc() -> (r: int) {
	switch 1 {
	case 1: r += 1; fallthrough
	case 2: r += 2
	}
	return
}

// @Verif ensures result == 21
order_of_defers_wrong :: proc() -> int { x := 0; { defer x = x * 10 + 2; defer x = x * 10 + 1 }; return x }

// @Verif ensures n == 0
result_that_starts_as_something_wrong :: proc() -> (n: int = 5) { return }

// @Verif ensures result == 12
reversed_wrong :: proc() -> (n: int) { #reverse for x in ([3]int{0, 1, 2}) do n = n * 10 + x; return }

// @Verif ensures result == 1
out_of_a_block_wrong :: proc(b: bool) -> int { r := 1; exit: { if b do break exit; r = 2 }; return r }

// There are many NaNs, and they have different bits.
// @Verif requires a != a && b != b
// @Verif ensures result
bits_of_nan_wrong :: proc(a, b: f32) -> bool { return transmute(u32)a == transmute(u32)b }

// @Verif ensures result == x
through_a_float_wrong :: proc(x: u32) -> u32 { return transmute(u32)transmute(f32)x }

// @Verif requires 0 <= i && i < len(a)
// @Verif ensures forall k in 0..<len(a) :: a[k] == old(a)[k]
order_after_remove_wrong :: proc(a: ^[dynamic]int, i: int) { unordered_remove(a, i) }

// @Verif ensures len(a) == n
longer_wrong :: proc(a: ^[dynamic]int, n: int) { if n == 3 do resize(a, 4) }

// @Verif ensures result == len(a)
capacity_wrong :: proc(a: ^[dynamic]int) -> int { return cap(a) }

// @Verif ensures a[0] == old(a)[0]
// @Verif requires len(a) > 0
sorted_wrong :: proc(a: []int) { slice.sort(a) }

// @Verif ensures result == 3
variadic_wrong :: proc() -> int { return how_many(1, 2) }
how_many :: proc(numbers: ..int) -> int { return len(numbers) }

// The index can be out of bounds.
// @Verif ensures true
print_wrong :: proc(a: []int) { fmt.println(a[3]) }

// With -debug it is another one.
// @Verif ensures result == 2
build_wrong :: proc() -> int { when ODIN_DEBUG { return 1 } else { return 2 } }

// @Verif ensures result == f(1)
nil_procedure_wrong :: proc(f: proc(x: int) -> int) -> int { g: proc(x: int) -> int; return g(1) }

// @Verif ensures result == 0
unwritten_wrong :: proc() -> int { x: int = ---; return x }

Mode :: enum { Fast, Safe }
MODE :: Mode.Safe
when MODE == .Fast { LIMIT :: 1 } else { LIMIT :: 2 }

// @Verif ensures result == 1
other_branch_wrong :: proc() -> int { return LIMIT }
