package procedures

// Claims that somebody breaks with a procedure that is nil, counts its calls or writes to what it gets. main shows each of them.

counter := 0

Op :: struct { run: proc(a: []int) -> int, size: int }
Step :: struct { f: proc(x: int) -> int, size: int }
Box :: struct { a: []int }

next :: proc() -> int { counter += 1; return counter }
next_of :: proc(x: int) -> int { counter += x; return counter }
read :: proc(a: []int) -> int { return a[0] if len(a) > 0 else 0 }
bump :: proc(a: []int) -> int {
	if len(a) == 0 do return 0
	a[0] += 1
	return a[0]
}
change :: proc(b: Box) -> int {
	if len(b.a) == 0 do return 0
	b.a[0] += 1
	return b.a[0]
}

// NIL

// @Verif ensures !result
nil_parameter_wrong :: proc(f: proc()) -> bool { return f == nil }

// @Verif ensures !result
nil_copy_wrong :: proc(f: proc()) -> bool {
	saved := f
	return saved == nil
}

same :: proc(f: proc()) -> proc() { return f }

// @Verif ensures !result
nil_by_helper_wrong :: proc(f: proc()) -> bool { return same(f) == nil }

// @Verif ensures result == (f == nil)
is_nil :: proc(f: proc()) -> bool { return f == nil }

// @Verif ensures !result
nil_passed_on_wrong :: proc(f: proc()) -> bool { return is_nil(f) }

// @Verif ensures !result
nil_in_struct_wrong :: proc(f: proc(a: []int) -> int) -> bool {
	o := Op{f, 1}
	return o.run == nil
}

// @Verif ensures !result
nil_in_array_wrong :: proc(f: proc()) -> bool {
	fs := [2]proc(){f, f}
	return fs[1] == nil
}

// @Verif ensures !result
nil_chosen_wrong :: proc(f, g: proc(), x: bool) -> bool {
	h := f if x else g
	return h == nil
}

// @Verif ensures !result
nil_default_wrong :: proc(f: proc() = nil) -> bool {
	g := f
	return g == nil
}

// It is called, but only after it was looked at.
// @Verif ensures result == 1
nil_early_wrong :: proc(f: proc(x: int) -> int, x: int) -> int {
	saved := f
	if saved == nil do return 0
	_ = f(x)
	return 1
}

// SOMETHING ELSE EACH TIME

// @Verif requires f != nil
// @Verif ensures result
twice_wrong :: proc(f: proc() -> int) -> bool { return f() == f() }

// @Verif requires s.f != nil
// @Verif ensures result
twice_of_field_wrong :: proc(s: Step, x: int) -> bool {
	first := s.f(x)
	return first == s.f(x)
}

// @Verif requires len(fs) > 0 && fs[0] != nil
// @Verif ensures result
twice_of_element_wrong :: proc(fs: []proc(x: int) -> int, x: int) -> bool {
	first := fs[0](x)
	return first == fs[0](x)
}

// @Verif requires s.f != nil
// @Verif ensures true
step :: proc(s: Step, x: int) -> int { return s.f(x) }

// @Verif requires s.f != nil
// @Verif ensures result
twice_by_another_wrong :: proc(s: Step, x: int) -> bool {
	first := step(s, x)
	return first == step(s, x)
}

// @Verif requires f != nil && is_pure(f)
// @Verif ensures result
twice :: proc(f: proc(x: int) -> int, x: int) -> bool {
	first := f(x)
	return first == f(x)
}

// Nobody has said that this one is pure.
// @Verif requires f != nil
// @Verif ensures result
passed_to_twice_wrong :: proc(f: proc(x: int) -> int, x: int) -> bool { return twice(f, x) }

// @Verif requires f != nil
// @Verif requires x > 0 ==> is_pure(f)
// @Verif ensures result
pure_if_positive_wrong :: proc(f: proc(x: int) -> int, x: int) -> bool {
	first := f(x)
	return first == f(x)
}

// @Verif requires f != nil
// @Verif ensures is_pure(f)
says_it_wrong :: proc(f: proc(x: int) -> int) {}

// Only what the caller reads counts.
// @Verif requires f != nil
// @Verif ensures result
asserted_wrong :: proc(f: proc(x: int) -> int, x: int) -> bool {
	first := f(x)
	// @Verif assert first == f(x)
	return first == f(x)
}

// @Verif requires f != nil && 0 <= n && n < 9
// @Verif ensures result
in_invariant_wrong :: proc(f: proc(x: int) -> int, n: int) -> bool {
	first := f(1)
	// @Verif invariant first == f(1)
	for i in 0..<n do _ = f(1)
	return first == f(1)
}

// A WRITE

// @Verif requires f != nil
// @Verif ensures result == 2
writes_wrong :: proc(f: proc(a: []int) -> int) -> int {
	a := []int{2}
	_ = f(a)
	return a[0]
}

// @Verif requires f != nil
// @Verif ensures result
writes_twice_wrong :: proc(f: proc(a: []int) -> int) -> bool {
	a := []int{2}
	first := f(a)
	second := f(a)
	return first == second
}

// @Verif requires op.run != nil
// @Verif ensures result == 2
member_wrong :: proc(op: Op) -> int {
	a := []int{2}
	_ = op.run(a)
	return a[0]
}

// @Verif requires f != nil
// @Verif ensures result == 2
boxed_wrong :: proc(f: proc(b: Box) -> int) -> int {
	a := []int{2}
	_ = f(Box{a})
	return a[0]
}

// @Verif requires f != nil && len(a) > 0
// @Verif ensures result == old(a[0])
of_caller_wrong :: proc(f: proc(a: []int) -> int, a: []int) -> int {
	_ = f(a)
	return a[0]
}

// @Verif requires f != nil
// @Verif ensures result == 2
maybe_read_wrong :: proc(f: proc(a: []int) -> int, x: bool) -> int {
	g := f if x else read
	a := []int{2}
	_ = g(a)
	return a[0]
}

// @Verif requires o != nil && f != nil
// @Verif ensures result == 2
stored_wrong :: proc(o: ^Op, f: proc(a: []int) -> int) -> int {
	o.run = f
	a := []int{2}
	_ = o.run(a)
	return a[0]
}

// @Verif has_size :: pred(o: Op) { o.size > 0 }
// @Verif is_zero_for_nothing :: pred(o: Op) { o.run(nil) == 0 }

// The pred is about the same struct, but it doesn't call anything.
// @Verif requires has_size(o) && o.run != nil
// @Verif ensures result == 2
by_pred_wrong :: proc(o: Op) -> int {
	a := []int{2}
	_ = o.run(a)
	return a[0]
}

// @Verif ensures result == f(a)
once :: proc(f: proc(a: []int) -> int, a: []int) -> int { return f(a) }

// @Verif requires f != nil
// @Verif ensures result == 2
passed_to_once_wrong :: proc(f: proc(a: []int) -> int) -> int {
	a := []int{2}
	_ = once(f, a)
	return a[0]
}

// @Verif requires is_zero_for_nothing(o) && o.run != nil
// @Verif ensures result == 2
with_zero :: proc(o: Op) -> int {
	a := []int{2}
	_ = o.run(a)
	return a[0]
}

// @Verif requires f != nil
// @Verif ensures result == 2
in_literal_wrong :: proc(f: proc(a: []int) -> int) -> int { return with_zero({f, 1}) }

// What is returned isn't pure either.
// @Verif requires f != nil
// @Verif ensures result.run(nil) == result.run(nil)
make_op_wrong :: proc(f: proc(a: []int) -> int) -> Op { return {f, 1} }

// ONE THAT IS KNOWN TO WRITE, ALSO IF IT DOESN'T LOOK LIKE IT

by_copy :: proc(b: Box) -> int {
	x := b.a
	if len(x) > 0 do x[0] = 7
	return 1
}
by_copied_box :: proc(b: Box) -> int {
	c := b
	if len(c.a) > 0 do c.a[0] = 7
	return 1
}
by_call :: proc(b: Box) -> int { return bump(b.a) }
by_loop :: proc(b: Box) -> int {
	for &x in b.a do x = 7
	return 1
}

// @Verif ensures result == f(b)
once_with_box :: proc(f: proc(b: Box) -> int, b: Box) -> int { return f(b) }

// @Verif ensures result == 2
bump_wrong :: proc() -> int {
	a := []int{2}
	_ = once(bump, a)
	return a[0]
}

// @Verif ensures result == 2
field_wrong :: proc() -> int { return with_zero({bump, 1}) }

// @Verif ensures result == 2
change_wrong :: proc() -> int {
	a := []int{2}
	_ = once_with_box(change, {a})
	return a[0]
}

// @Verif ensures result == 2
by_copy_wrong :: proc() -> int {
	a := []int{2}
	_ = once_with_box(by_copy, {a})
	return a[0]
}

// @Verif ensures result == 2
by_copied_box_wrong :: proc() -> int {
	a := []int{2}
	_ = once_with_box(by_copied_box, {a})
	return a[0]
}

// @Verif ensures result == 2
by_call_wrong :: proc() -> int {
	a := []int{2}
	_ = once_with_box(by_call, {a})
	return a[0]
}

// @Verif ensures result == 2
by_loop_wrong :: proc() -> int {
	a := []int{2}
	_ = once_with_box(by_loop, {a})
	return a[0]
}

// @Verif ensures result == 2
literal_wrong :: proc() -> int {
	a := []int{2}
	_ = once(proc(a: []int) -> int { if len(a) > 0 do a[0] = 5; return 1 }, a)
	return a[0]
}

// FOR ANY TYPE, ALSO FOR A SLICE

Any_Step :: struct($T: typeid) { f: proc(x: T) -> int, size: int }

// @Verif ensures true
apply_any :: proc(f: proc(x: $T) -> int, x: T) -> int { return f(x) }

// @Verif requires s.f != nil
// @Verif ensures true
any_step :: proc(s: Any_Step($T), x: T) -> int { return s.f(x) }

// @Verif requires f != nil && len(a) > 0
// @Verif ensures result == old(a[0])
any_wrong :: proc(f: proc(a: []int) -> int, a: []int) -> int {
	_ = apply_any(f, a)
	return a[0]
}

// @Verif requires s.f != nil && len(a) > 0
// @Verif ensures result == old(a[0])
any_step_wrong :: proc(s: Any_Step([]int), a: []int) -> int {
	_ = any_step(s, a)
	return a[0]
}

// @Verif requires len(a) > 0
// @Verif ensures result == old(a[0])
any_bump_wrong :: proc(a: []int) -> int {
	_ = apply_any(bump, a)
	return a[0]
}

main :: proc() {
	assert(nil_parameter_wrong(nil) && nil_copy_wrong(nil) && nil_by_helper_wrong(nil) && nil_passed_on_wrong(nil) && nil_in_struct_wrong(nil))
	assert(nil_in_array_wrong(nil) && nil_chosen_wrong(nil, nil, true) && nil_default_wrong() && nil_early_wrong(nil, 1) == 0)
	assert(!twice_wrong(next) && !twice_of_field_wrong({next_of, 1}, 1) && !twice_of_element_wrong({next_of}, 1) && !twice_by_another_wrong({next_of, 1}, 1))
	assert(!passed_to_twice_wrong(next_of, 1) && !pure_if_positive_wrong(next_of, -1) && !asserted_wrong(next_of, 1) && !in_invariant_wrong(next_of, 2))
	assert(writes_wrong(bump) == 3 && !writes_twice_wrong(bump) && member_wrong({bump, 1}) == 3 && boxed_wrong(change) == 3 && of_caller_wrong(bump, {2}) == 3)
	o: Op
	assert(maybe_read_wrong(bump, true) == 3 && stored_wrong(&o, bump) == 3 && by_pred_wrong({bump, 1}) == 3 && passed_to_once_wrong(bump) == 3 && in_literal_wrong(bump) == 3)
	assert(any_wrong(bump, {2}) == 3 && any_step_wrong({bump, 1}, {2}) == 3 && any_bump_wrong({2}) == 3)
	a := []int{2}
	assert(make_op_wrong(bump).run(a) != make_op_wrong(bump).run(a))
	assert(bump_wrong() == 3 && field_wrong() == 3 && change_wrong() == 3 && by_copy_wrong() == 7 && by_copied_box_wrong() == 7 && by_call_wrong() == 3 && by_loop_wrong() == 7 && literal_wrong() == 5)
}
