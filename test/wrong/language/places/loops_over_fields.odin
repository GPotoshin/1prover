package places

// Odin asks a dynamic array for its length in every round, also if it is in a struct.

Basket :: struct { items: [dynamic]int, n: int }
Basket_Inside :: struct { inner: Basket }

// @Verif requires len(s.items) == 2
// @Verif ensures result == 2
appended_wrong :: proc(s: ^Basket) -> (result: int) {
	for p in s.items {
		if len(s.items) < 4 do append(&s.items, 0)
		result += 1
	}
	return
}

// @Verif requires len(s.items) == 2
// @Verif ensures result == 2
popped_wrong :: proc(s: ^Basket) -> (result: int) {
	for p in s.items {
		pop(&s.items)
		result += 1
	}
	return
}

push :: proc(s: ^Basket) { if len(s.items) < 4 do append(&s.items, 0) }

// @Verif requires len(s.items) == 2
// @Verif ensures result == 2
by_helper_wrong :: proc(s: ^Basket) -> (result: int) {
	for p in s.items {
		push(s)
		result += 1
	}
	return
}

// @Verif requires len(o.inner.items) == 2
// @Verif ensures result == 2
inner_wrong :: proc(o: ^Basket_Inside) -> (result: int) {
	for p in o.inner.items {
		push(&o.inner)
		result += 1
	}
	return
}

// @Verif requires len(s.items) == 2
// @Verif ensures result == 2
local_wrong :: proc(s: Basket) -> (result: int) {
	t: Basket
	append(&t.items, 1, 2)
	for p in t.items {
		if len(t.items) < 4 do append(&t.items, 0)
		result += 1
	}
	return
}

// @Verif requires len(s.items) == 2
// @Verif ensures result == 2
by_pointer_wrong :: proc(s: ^Basket) -> (result: int) {
	items := &s.items
	for p in s.items {
		if len(items) < 4 do append(items, 0)
		result += 1
	}
	return
}

// @Verif requires len(s.items) == 2
// @Verif ensures result == 2
replaced_wrong :: proc(s: ^Basket) -> (result: int) {
	for p in s.items {
		s.items = {}
		result += 1
	}
	return
}

// @Verif requires len(s.items) == 2
// @Verif ensures result == 2
emptied_wrong :: proc(s: ^Basket) -> (result: int) {
	for p in s.items {
		s^ = {}
		result += 1
	}
	return
}


Pair_Inside :: struct { a, b: int }
Pairs_Inside :: struct { all: []Pair_Inside }

// @Verif requires len(ps.all) == 2 && ps.all[1].a == 1
written_later_wrong :: proc(ps: Pairs_Inside) {
	for p, i in ps.all {
		if i == 0 do ps.all[1].a = 5
		assert(i != 1 || p.a == 1)
	}
}

// @Verif requires len(ps.all) == 2 && ps.all[1].a == 1
written_through_a_copy_wrong :: proc(ps: Pairs_Inside) {
	other := ps
	for p, i in ps.all {
		if i == 0 do other.all[1] = {}
		assert(i != 1 || p.a == 1)
	}
}

// @Verif requires len(a) > 0
// @Verif ensures result == a[1:]
rest_of :: proc(a: []int) -> []int { return a[1:] }

// @Verif requires len(a) > 1
// @Verif ensures a[1] == old(a[1])
writes_to_the_rest_wrong :: proc(a: []int) {
	rest := rest_of(a)
	rest[0] += 7
}

rest_without_clauses :: proc(a: []int) -> []int { return a[1:] }

// @Verif requires len(a) > 1
// @Verif ensures a[1] == old(a[1])
writes_by_helper_wrong :: proc(a: []int) {
	rest := rest_without_clauses(a)
	rest[0] += 7
}

// @Verif requires len(a) > 1
// @Verif ensures a[1] == old(a[1])
writes_by_variable_wrong :: proc(a: []int) {
	f := rest_of
	rest := f(a)
	rest[0] += 7
}
