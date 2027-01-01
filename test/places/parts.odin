package places

// s := a[1:4] copies nothing: its elements are those of a.

// @Verif requires 0 <= low && low <= 3
// @Verif ensures forall i in 0..<5 :: result[i] == (9 if i == low else i)
write_through_a_part :: proc(low: int) -> [5]int {
	a := [5]int{0, 1, 2, 3, 4}
	s := a[low:4]
	s[0] = 9
	return a
}

// @Verif ensures result == {5, 8, 9}
read_through_a_part :: proc() -> [3]int {
	a := [5]int{1, 2, 3, 4, 5}
	s := a[1:4]
	a[2] = 8
	t := s[1:]
	t[1] = 9
	return {len(s) + len(t), s[1], a[3]}
}

// @Verif ensures forall i in 0..<len(s) :: s[i] == with
fill :: proc(s: []int, with: int) {
	// @Verif invariant forall j in 0..<i :: s[j] == with
	for i in 0..<len(s) do s[i] = with
}

// @Verif ensures result == {1, 7, 7, 4}
part_of_an_array_in_a_call :: proc() -> [4]int {
	a := [4]int{1, 2, 3, 4}
	s := a[1:3]
	fill(s, 7)
	return a
}

// @Verif requires len(a) >= 3
// @Verif ensures a[0] == old(a)[0] && a[1] == 5 && forall i in 2..<len(a) :: a[i] == old(a)[i]
part_of_a_parameter :: proc(a: []int) {
	s := a[1:2]
	fill(s, 5)
}

// @Verif requires 0 <= n && n <= 4
// @Verif ensures result[0] == 1 && forall i in 1..<5 :: result[i] == (0 if i <= n else i + 1)
loop_over_a_part :: proc(n: int) -> [5]int {
	a := [5]int{1, 2, 3, 4, 5}
	s := a[1:]
	// @Verif invariant a[0] == 1 && forall j in 1..<5 :: a[j] == (0 if j <= i else j + 1)
	for i in 0..<n do s[i] = 0
	return a
}

// @Verif ensures result == {2, 3, 4}
by_reference :: proc() -> [3]int {
	a := [3]int{1, 2, 3}
	for &x in a do x += 1
	return a
}

// @Verif ensures forall i in 0..<len(a) :: a[i] == i
numbers :: proc(a: []int) {
	// @Verif invariant forall j in 0..<i :: a[j] == j
	for &x, i in a do x = i
}

// @Verif ensures result == [2][3]int{{0, 1, 2}, {3, 4, 5}}
rows_by_reference :: proc() -> [2][3]int {
	g: [2][3]int
	for &row, y in g do for &cell, x in row do cell = y * 3 + x
	return g
}

// @Verif ensures result == 13
own_slice :: proc() -> int {
	s := []int{4, 5, 6}
	s[1] = 3
	return s[0] + s[1] + s[2]
}
