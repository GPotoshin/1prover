package maps

// It can overflow.
// @Verif ensures result == sum(m)
total_wrong :: proc(m: map[int]int) -> int {
	t := 0
	for _, v in m do t += v
	return t
}

// One of them is negative.
// @Verif requires fits(int, sum(m))
// @Verif ensures forall k in m :: m[k] <= sum(m)
part_wrong :: proc(m: map[int]int) {}

// Not all of them after a break
// @Verif requires forall k in m :: m[k] >= 0 && m[k] < 10
// @Verif requires fits(int, sum(m))
// @Verif ensures result == sum(m)
break_wrong :: proc(m: map[int]int) -> int {
	t := 0
	// @Verif invariant t == sum(seen(m))
	for _, v in m {
		t += v
		if v == 3 do break
	}
	return t
}

// The key of this round isn't in there yet.
// @Verif ensures true
too_early_wrong :: proc(m: map[int]int) {
	for k in m {
		// @Verif assert k in seen(m)
	}
}

// @Verif ensures result == len(m)
count_wrong :: proc(m: map[int]u8) -> int {
	n := 0
	// @Verif invariant n == len(seen(m))
	for _, v in m {
		if v == 0 do continue
		n += 1
	}
	return n
}

// The values are others now.
// @Verif requires forall k in m^ :: m[k] >= 0 && m[k] < 10
// @Verif ensures sum(m^) == old(sum(m^))
change_wrong :: proc(m: ^map[int]int) {
	if m == nil do return
	for _, &v in m do v += 1
}

// @Verif ensures sum(result) == 5
twice_wrong :: proc() -> map[int]int {
	m := make(map[int]int)
	m[1] = 2
	m[1] = 3
	return m
}

// The order is another one each time.
// @Verif requires len(m) > 0
// @Verif ensures forall k in m :: m[k] <= result
last_wrong :: proc(m: map[int]int) -> int {
	last := 0
	// @Verif invariant forall k in seen(m) :: m[k] <= last
	for _, v in m do last = v
	return last
}

// Two keys, and nobody knows which one comes last.
// @Verif ensures result == 5
last_of_two_wrong :: proc() -> int {
	m := make(map[int]int)
	m[1], m[7] = 4, 5
	last := 0
	for _, v in m do last = v
	return last
}

// Outside of a loop nothing has been seen.
// @Verif ensures len(seen(m)) == 0
outside_wrong :: proc(m: map[int]int) {}

Scores :: map[string]int
Player :: struct { scores: Scores, level: int }

// @Verif ensures result == 8
named_maps_wrong :: proc() -> int {
	p := Player{scores = make(Scores), level = 3}
	p.scores["a"] = 4
	return p.scores["a"] + p.level
}
