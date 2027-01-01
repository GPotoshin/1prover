package places

// After the first round the names stand for something else
// @Verif ensures result == 0
late_alias_wrong :: proc() -> int {
	a := make([]int, 3)
	b := make([]int, 3)
	// @Verif invariant len(a) == 3 && len(b) == 3
	// @Verif invariant a[0] == 0
	for i in 0..<2 {
		b[0] = 5
		b = a
	}
	return a[0]
}

// @Verif ensures result == 0
late_part_wrong :: proc() -> int {
	a := make([]int, 3)
	b := make([]int, 3)
	// @Verif invariant len(a) == 3 && len(b) == 3
	// @Verif invariant a[0] == 0
	for i in 0..<2 {
		b[0] = 5
		b = a[:]
	}
	return a[0]
}

// @Verif ensures result == 0
late_pointer_wrong :: proc() -> int {
	x, y := 0, 0
	p := &y
	// @Verif invariant x == 0
	for i in 0..<2 {
		p^ = 5
		p = &x
	}
	return x
}

// @Verif ensures result == 0
after_branch_wrong :: proc(c: bool) -> int {
	a := make([]int, 3)
	b := make([]int, 3)
	if c do b = a
	b[0] = 5
	return a[0]
}
// @Verif ensures result == 9
stale_wrong :: proc() -> int {
	a: [dynamic]int
	append(&a, 1)
	s := a[:]
	// @Verif invariant len(a) >= 1 && a[0] == 1 || a[0] == 9
	// @Verif invariant len(a) >= 1
	for i in 0..<50 {
		append(&a, 2)
		a[0] = 9
	}
	a[0] = 9
	return s[0]
}

// @Verif ensures result == 7
stale_slice_wrong :: proc() -> int {
	a := make([]int, 3)
	s := a
	// @Verif invariant len(a) == 3
	for i in 0..<5 {
		a = make([]int, 3)
	}
	a[0] = 7
	return s[0]
}

// @Verif ensures result == 0
outer_wrong :: proc() -> int {
	a := make([]int, 3)
	b := make([]int, 3)
	i := 0
	// @Verif invariant len(a) == 3 && len(b) == 3 && a[0] == 0
	for {
		if i > 2 do break
		b[0] = 5
		i += 1
		if i == 1 { b = a; continue }
	}
	return a[0]
}

// @Verif ensures result == 0
map_wrong :: proc() -> int {
	a := make(map[int]int)
	b := make(map[int]int)
	// @Verif invariant !(1 in a)
	for i in 0..<2 {
		b[1] = 5
		b = a
	}
	return a[1]
}

// @Verif ensures result == 0
swap_wrong :: proc() -> int {
	a, b := make([]int, 2), make([]int, 3)
	s := a
	a, b = b, a
	s[0] = 4
	return b[0]
}

// @Verif ensures result == 2
swap_length_wrong :: proc(n: int) -> int {
	a, b := make([]int, 2), make([]int, 3)
	// @Verif invariant len(a) + len(b) == 5
	for i in 0..<n do a, b = b, a
	return len(a)
}

// @Verif ensures result == 0
take_wrong :: proc() -> int {
	a: []int
	b := make([]int, 3)
	a = b
	a[1] = 5
	return b[1]
}

// What b has is deleted at the end of its block, and a still has it then.
// @Verif ensures result == 0
deleted_wrong :: proc() -> int {
	a: []int
	{
		b := make([]int, 3)
		defer delete(b)
		a = b
	}
	return a[0]
}

// @Verif ensures result == 1
used_twice_wrong :: proc() -> int {
	a, b: [dynamic]int
	append(&b, 1)
	a = b
	append(&a, 2)
	return len(b)
}
