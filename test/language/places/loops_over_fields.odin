package places

// A loop over a slice that is in a struct. What the body writes to its memory is seen by the next rounds.

Counted :: struct { a, b: int }
Counts :: struct { all: []Counted }
Basket :: struct { items: [dynamic]int, n: int }
Bytes :: struct { bytes: []u8, used: int }

// @Verif ensures result ==> exists i in 0..<len(c.all) :: c.all[i].a > 0
// @Verif ensures !result ==> forall i in 0..<len(c.all) :: c.all[i].a <= 0
any_positive :: proc(c: Counts) -> bool {
	for one in c.all do if one.a > 0 do return true
	return false
}

// @Verif requires len(c.all) == 2
// @Verif ensures result == 5
sees_what_is_written :: proc(c: Counts) -> (result: int) {
	// @Verif invariant i == 1 ==> c.all[1].a == 5
	// @Verif invariant i == 2 ==> result == 5
	for one, i in c.all {
		if i == 0 do c.all[1].a = 5
		if i == 1 do result = one.a
	}
	return
}

// @Verif requires len(s.items) == 2
// @Verif ensures result == 2 && s.n == 2
writes_another_field :: proc(s: ^Basket) -> (result: int) {
	s.n = 0
	// @Verif invariant result == i && s.n == i && len(s.items) == 2
	for p, i in s.items {
		s.n += 1
		result += 1
	}
	return
}

// @Verif ensures len(s.items) == old(len(s.items))
// @Verif ensures forall i in 0..<len(s.items) :: s.items[i] == 0
writes_elements :: proc(s: ^Basket) { for p, i in s.items do s.items[i] = 0 }

// What is returned is a part of what the caller has. That can be proved, and only a call of it isn't supported.
// @Verif requires 0 <= b.used && b.used <= len(b.bytes)
// @Verif ensures result == b.bytes[b.used:]
unused :: proc(b: Bytes) -> []u8 { return b.bytes[b.used:] }

// @Verif requires len(a) > 0
// @Verif ensures result0 == a[1:] && result1 == a[0]
without_first :: proc(a: []int) -> ([]int, int) { return a[1:], a[0] }


main :: proc() {
	c := Counts{[]Counted{{0, 1}, {3, 4}}}
	assert(any_positive(c) && sees_what_is_written(c) == 5)
	s: Basket
	append(&s.items, 1, 2)
	assert(writes_another_field(&s) == 2 && s.n == 2)
	writes_elements(&s)
	assert(s.items[0] == 0 && s.items[1] == 0)
	assert(len(unused({[]u8{1, 2, 3}, 1})) == 2)
	rest, one := without_first([]int{7, 8})
	assert(len(rest) == 1 && one == 7)
}
