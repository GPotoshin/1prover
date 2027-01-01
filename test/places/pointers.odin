package places

// p := &x is another name for x: whatever is written through one of them can be read through the other one.

Point :: struct { x, y: int }
Box :: struct { at: Point, size: int }

// @Verif requires 0 <= n && n < 100
// @Verif ensures result == 11 * n + 11
both_ways :: proc(n: int) -> int {
	x := 1
	p := &x
	p^ = n
	x += 1
	return p^ * 10 + x
}

// @Verif requires 0 <= n && n < 100
// @Verif ensures result == 2 * n + 2
two_pointers :: proc(n: int) -> int {
	x := n
	p := &x
	q := p
	q^ += 1
	p^ *= 2
	return x
}

// @Verif ensures result == ([2]int{1, 7} if choose else [2]int{7, 2})
one_of_two :: proc(choose: bool) -> [2]int {
	x, y := 1, 2
	p := &x
	if choose do p = &y
	p^ = 7
	return {x, y}
}

// @Verif requires 0 <= i && i < 4
// @Verif ensures forall j in 0..<4 :: result[j] == (9 if j == i else j)
into_an_array :: proc(i: int) -> [4]int {
	a := [4]int{0, 1, 2, 3}
	i := i
	p := &a[i]
	i = 0 // p stays where it is
	p^ = 9
	return a
}

// @Verif ensures result == Box{{1, y}, 3}
into_a_struct :: proc(y: int) -> Box {
	b := Box{{1, 2}, 3}
	p := &b.at
	q := &p.y
	q^ = y
	return b
}

// @Verif ensures p^ == old(p^) + 1
// @Verif requires p^ < 1000
increase :: proc(p: ^int) { p^ += 1 }

// @Verif ensures p.y == old(p.y) && p.x == x
set_x :: proc(p: ^Point, x: int) { p.x = x }

// @Verif ensures a^ == old(b^) && b^ == old(a^)
swap :: proc(a, b: ^int) { a^, b^ = b^, a^ }

// @Verif requires 0 <= n && n < 900
// @Verif ensures result == Point{n + 2, 5}
through_calls :: proc(n: int) -> Point {
	v := Point{n, 5}
	increase(&v.x)
	p := &v
	increase(&p.x)
	return v
}

// @Verif requires 0 <= i && i < j && j < 4
// @Verif ensures result[i] == j && result[j] == i && (forall k in 0..<4 :: k != i && k != j ==> result[k] == k)
swap_elements :: proc(i, j: int) -> [4]int {
	a := [4]int{0, 1, 2, 3}
	swap(&a[i], &a[j])
	return a
}

// @Verif requires 0 <= n && n < 1000
// @Verif ensures result == n
count_through :: proc(n: int) -> int {
	x := 0
	p := &x
	// @Verif invariant x == i
	for i in 0..<n do p^ += 1
	return x
}

// The outer x has no name in the loop, only p.
// @Verif requires 0 <= n && n < 1000
// @Verif ensures result == n + 3
behind_a_shadow :: proc(n: int) -> int {
	x := 3
	p := &x
	{
		x := 50
		// @Verif invariant p^ == 3 + i && x == 50
		for i in 0..<n do p^ += 1
		x += 1
	}
	return x
}

// new(int) has no name at all.
// @Verif requires 0 <= n && n < 1000
// @Verif ensures result == [2]int{n, 5}
new_ones :: proc(n: int) -> [2]int {
	p, q := new(int), new(int)
	// @Verif invariant p^ == i && q^ == 0
	for i in 0..<n do p^ += 1
	q^ = 5
	return {p^, q^}
}

// @Verif ensures result == n + 1
// @Verif requires n < 1000
literal :: proc(n: int) -> int {
	p := &Point{n, 2}
	q := p
	q.x += 1
	return p.x
}

// @Verif requires p != nil
// @Verif ensures result == p^
only_read :: proc(p: ^int) -> int { return p^ }

// @Verif ensures result == 5
array_behind_a_pointer :: proc() -> int {
	a := [3]int{1, 2, 3}
	p := &a
	p[1] = 1
	total := 0
	for x in p do total += x
	return total + len(p) - len(a)
}

// @Verif requires 0 <= n && n < 100
// @Verif ensures result == n * 2 + 1
at_the_end :: proc(n: int) -> int {
	x := n
	{
		p := &x
		defer p^ += 1
		p^ *= 2
	}
	return x
}
