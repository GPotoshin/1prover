package maps

/*
What a loop over a map has seen: seen(m) is the part of m from the rounds before, and sum(m) adds up what belongs to the keys.
Most loops need no invariant, because what an ensures says about m is tried for seen(m).
*/

// @Verif requires forall k in m :: m[k] >= 0
// @Verif requires fits(int, sum(m))
// @Verif ensures result == sum(m)
total :: proc(m: map[int]int) -> int {
	t := 0
	for _, v in m do t += v
	return t
}

// The same, and the invariant is there
// @Verif requires (forall k in m :: m[k] >= 0) && fits(int, sum(m))
// @Verif ensures result == sum(m)
total_of_names :: proc(m: map[string]int) -> int {
	t := 0
	// @Verif invariant t == sum(seen(m))
	for _, v in m do t += v
	return t
}

// @Verif requires forall k in m :: m[k] >= 0
// @Verif ensures forall k in m :: m[k] <= result
// @Verif ensures len(m) > 0 ==> exists k in m :: m[k] == result
largest :: proc(m: map[int]int) -> int {
	best := 0
	/* @Verif
	invariant forall k in seen(m) :: m[k] <= best
	invariant len(seen(m)) > 0 ==> exists k in seen(m) :: seen(m)[k] == best
	invariant len(seen(m)) == 0 ==> best == 0
	*/
	for _, v in m do if v > best do best = v
	return best
}

// @Verif ensures result == exists k in m :: m[k] == x
has_value :: proc(m: map[string]int, x: int) -> bool {
	for _, v in m do if v == x do return true
	return false
}

// @Verif ensures result == forall k in m :: m[k] > 0
all_positive :: proc(m: map[int]int) -> bool {
	ok := true
	for _, v in m do if v <= 0 do ok = false
	return ok
}

// @Verif ensures result == len(m)
how_many :: proc(m: map[int]bool) -> int {
	n := 0
	for _ in m do n += 1
	return n
}

// @Verif ensures sum(result) == Zahl(n) + 5
put_in :: proc(n: int) -> map[int]int {
	m := make(map[int]int)
	m[1] = n
	m[2] = 5
	m[3] = 7
	delete_key(&m, 3)
	return m
}

// Each value changes, and the keys stay.
// @Verif ensures result == 0
all_zero :: proc() -> int {
	m := make(map[int]int)
	defer delete(m)
	m[1], m[5] = 3, 4
	// @Verif invariant forall k in seen(m) :: m[k] == 0
	for _, &v in m do v = 0
	t := 0
	// @Verif invariant t == sum(seen(m))
	// @Verif invariant forall k in m :: m[k] == 0
	for _, v in m do t += v
	return t
}

// Two maps, and each loop has its own part
// @Verif requires len(a) <= 1000 && len(b) <= 1000
// @Verif ensures result == len(a) * len(b)
pairs :: proc(a: map[int]bool, b: map[string]bool) -> int {
	n := 0
	// @Verif invariant n == len(seen(a)) * len(b)
	for _ in a {
		// @Verif invariant n == len(seen(a)) * len(b) + len(seen(b))
		for _ in b do n += 1
	}
	return n
}

// The key of this round hasn't been seen
// @Verif ensures true
is_new :: proc(m: map[int]int) {
	for k in m {
		// @Verif assert k in m && k not_in seen(m)
	}
}

// 'continue' ends a round too
// @Verif ensures result <= len(m)
without_zeros :: proc(m: map[int]u8) -> int {
	n := 0
	// @Verif invariant n <= len(seen(m))
	for _, v in m {
		if v == 0 do continue
		n += 1
	}
	return n
}

// A name for a type of a map
Scores :: map[string]int
Distinct_Scores :: distinct map[string]int
Player :: struct { scores: Scores, others: Distinct_Scores, level: int }

// @Verif ensures result == 7
named_maps :: proc() -> int {
	p := Player{scores = make(Scores), others = make(Distinct_Scores), level = 3}
	p.scores["a"] = 4
	return p.scores["a"] + p.level + len(p.others)
}

// @Verif requires scores["a"] == 1
// @Verif ensures result == 1
first_score :: proc(scores: Scores) -> int { return scores["a"] }
