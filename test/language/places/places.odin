package places

// Names for the same memory, and which one of them owns it

// @Verif ensures result == n * 10 + 5
swap_slices :: proc(n: int) -> int {
	a, b := make([]int, 2), make([]int, 3)
	a[0], b[0] = 5, n
	a, b = b, a
	return a[0] * 10 + b[0]
}

// @Verif ensures result == 32
lengths :: proc() -> int {
	a, b := make([]int, 2), make([]int, 3)
	a, b = b, a
	return len(a) * 10 + len(b)
}

// @Verif ensures result == 4
with_a_name :: proc() -> int {
	a, b := make([]int, 2), make([]int, 3)
	s := a
	a, b = b, a
	s[0] = 4
	return b[0] * 10 + a[0] - 36
}

// @Verif ensures result == 7
alias :: proc() -> int {
	a := make([]int, 3)
	b := a
	b[0] = 7
	return a[0]
}

// @Verif ensures result == 7
alias_after :: proc() -> int {
	a := make([]int, 3)
	b := a
	a[0] = 7
	return b[0]
}

// @Verif ensures result == 7
assigned :: proc() -> int {
	a := make([]int, 3)
	b := make([]int, 4)
	b = a
	b[0] = 7
	return a[0]
}

// @Verif requires len(a) > 2
// @Verif ensures a[0] == 7
of_parameter :: proc(a: []int) {
	b := a
	b[0] = 7
}

// @Verif requires len(a) > 2
// @Verif ensures a[1] == 7
part_of_parameter :: proc(a: []int) {
	b: []int
	b = a[1:]
	b[0] = 7
}

// Two rows of a table, the old one and the new one
// @Verif ensures result >= 0
rows :: proc(n: int) -> int {
	before, now := make([]int, 10), make([]int, 10)
	// @Verif invariant len(before) == 10 && len(now) == 10
	// @Verif invariant forall k in 0..<10 :: before[k] >= 0
	for i in 0..<5 {
		// @Verif invariant len(before) == 10 && len(now) == 10
		// @Verif invariant forall k in 0..<10 :: before[k] >= 0
		// @Verif invariant forall k in 0..<j :: now[k] >= 0
		for j in 0..<10 do now[j] = before[9 - j]
		before, now = now, before
	}
	return before[0]
}

// The next level of a search takes the place of the last one.
// @Verif requires 0 <= n && n < 100
// @Verif ensures result == 1
levels :: proc(n: int) -> int {
	now: [dynamic]int
	append(&now, n)
	// @Verif invariant len(now) == 1
	for i in 0..<10 {
		next: [dynamic]int
		append(&next, now[0] / 2)
		delete(now)
		now = next
	}
	return len(now)
}

// Another part of the same slice in each round
// @Verif ensures result == (exists i in 0..<len(a) :: a[i] == x)
contains :: proc(a: []int, x: int) -> bool {
	rest := a
	// @Verif invariant len(rest) <= len(a)
	// @Verif invariant forall i in 0..<len(rest) :: rest[i] == a[len(a) - len(rest) + i]
	// @Verif invariant forall i in 0..<len(a) - len(rest) :: a[i] != x
	for len(rest) > 0 {
		if rest[0] == x do return true
		rest = rest[1:]
	}
	return false
}
