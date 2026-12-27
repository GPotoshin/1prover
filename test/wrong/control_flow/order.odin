package wrong

// What odin-prover has proved until 26 December 2026, although Odin does something else.

Large :: struct { a, b, c, d, e: int }

// @Verif ensures p.a == 5 && value == 1 && ok
bump :: proc(p: ^Large) -> (value: int, ok: bool) { p.a = 5; return 1, true }

// @Verif ensures result == x.a
first_field :: proc(x: Large, n: int) -> int { return x.a }

// Odin gives a large struct by reference, so the first argument is already changed by the second one: it returns 5.
// @Verif ensures result == 0
by_reference_wrong :: proc() -> int { x: Large; return first_field(x, bump(&x) or_else 0) }

// @Verif ensures len(a) == len(old(a)) + 100 && result == 7
// @Verif ensures forall i in 0..<len(old(a)) :: a[i] == old(a)[i]
append_many :: proc(a: ^[dynamic]int) -> int {
	// @Verif invariant len(a) == len(old(a)) + i && forall j in 0..<len(old(a)) :: a[j] == old(a)[j]
	for i in 0..<100 do append(a, i)
	return 7
}

// Odin looks up where a[0] is before the call, and after it the array is somewhere else: it returns 1.
// @Verif ensures result == 7
moved_away_wrong :: proc() -> int { a: [dynamic]int; append(&a, 1); a[0] = append_many(&a); return a[0] }

// @Verif ensures p.a == 5 && !result
never_true :: proc(p: ^Large) -> bool { p.a = 5; return false }

// The right side isn't calculated at all, so x.a is still 0.
// @Verif ensures result == 5
not_called_wrong :: proc() -> int { x: Large; ok := false; ok &&= never_true(&x); return x.a }
