package witnesses

// A witness is any value that the requires fits. Whoever calls it only has to show that there is one.
// The labels of Odin are snapshots, as the ones of a clause.

// @Verif witness n: Nat

// a[n] is the 7 that there is
// @Verif requires n < len(a) && a[n] == 7
// @Verif ensures result >= 0 && result <= n && a[result] == 7
find :: proc(a: []int) -> int {
	for x, i in a do if x == 7 do return i
	return -1
}

// @Verif requires len(a) > 3 && a[2] == 7
// @Verif ensures result in 0..=2
caller :: proc(a: []int) -> int { return find(a) }

// The own one fits, so it is about that one
// @Verif requires n < len(a) && a[n] == 7
// @Verif ensures result <= n
own :: proc(a: []int) -> int { return find(a) }

// @Verif requires len(a) > 1 && len(a) < 100 && a[0] == 0
// @Verif ensures int(a[0]) == len(a)
labels_right :: proc(a: []u8) {
	a[0] += 1
	// @Verif invariant a[0] == at(a[0], outer) + u8(i - 1)
	outer: for i in 1..<len(a) {
		a[0] += 1
	}
}

is_small :: proc(x: int) -> bool { return x < 10 }
