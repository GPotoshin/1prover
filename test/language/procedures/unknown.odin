package procedures

// A procedure that somebody gives. What isn't in the clauses isn't known about it: it can be nil, return something else each time and
// write to what it gets.

Op :: struct { run: proc(a: []int) -> int, size: int }
Box :: struct { a: []int }

read :: proc(a: []int) -> int { return a[0] if len(a) > 0 else 0 }
peek :: proc(b: Box) -> int { return b.a[0] if len(b.a) > 0 else 0 }

// A copy is nil if the one that it comes from is.
// @Verif ensures result == (f == nil)
is_nil :: proc(f: proc()) -> bool { return f == nil }

// @Verif ensures result == (f == nil)
copy_is_nil :: proc(f: proc()) -> bool {
	saved := f
	return saved == nil
}

// @Verif ensures result == (x if f == nil else f(x))
apply_a_copy_if :: proc(f: proc(x: int) -> int, x: int) -> int {
	g := f
	if g == nil do return x
	return g(x)
}

// The clauses say which one it is, and that one only reads.
// @Verif requires f == read
// @Verif ensures result == 2
it_reads :: proc(f: proc(a: []int) -> int) -> int {
	a := []int{2}
	_ = f(a)
	return a[0]
}

// @Verif requires f == read
// @Verif ensures result
it_reads_twice :: proc(f: proc(a: []int) -> int) -> bool {
	a := []int{2}
	first := f(a)
	second := f(a)
	return first == second
}

// @Verif requires op.run == read
// @Verif ensures result == 2
member_reads :: proc(op: Op) -> int {
	a := []int{2}
	_ = op.run(a)
	return a[0]
}

// @Verif requires f == peek
// @Verif ensures result == 2
it_reads_a_box :: proc(f: proc(b: Box) -> int) -> int {
	a := []int{2}
	_ = f(Box{a})
	return a[0]
}

// @Verif requires f != nil
// @Verif ensures result == 2
only_if_it_reads :: proc(f: proc(a: []int) -> int) -> int {
	a := []int{2}
	if f == read do _ = f(a)
	return a[0]
}

// A clause that calls it says that it is a function.
// @Verif ensures result == f(a)
once :: proc(f: proc(a: []int) -> int, a: []int) -> int { return f(a) }

// @Verif ensures result == 2
once_with_read :: proc() -> int {
	a := []int{2}
	_ = once(read, a)
	return a[0]
}

// @Verif is_zero_for_nothing :: pred(o: Op) { o.run(nil) == 0 }

// Also if it is a pred that does
// @Verif requires is_zero_for_nothing(o) && o.run != nil
// @Verif ensures result == 2
called_by_a_pred :: proc(o: Op) -> int {
	a := []int{2}
	_ = o.run(a)
	return a[0]
}

// @Verif ensures result == 2
called_by_a_pred_with_read :: proc() -> int { return called_by_a_pred({read, 1}) }

// And is_pure says it without a call.
// @Verif requires f != nil && is_pure(f)
// @Verif ensures result
twice :: proc(f: proc(x: int) -> int, x: int) -> bool {
	first := f(x)
	return first == f(x)
}

// @Verif requires f != nil && is_pure(f) && len(a) > 0
// @Verif ensures result == old(a[0])
it_changes_nothing :: proc(f: proc(a: []int) -> int, a: []int) -> int {
	for i in 0..<3 do _ = f(a)
	return a[0]
}

// @Verif requires f != nil
// @Verif requires x > 0 ==> is_pure(f)
// @Verif ensures x > 0 ==> result
twice_if_positive :: proc(f: proc(x: int) -> int, x: int) -> bool {
	first := f(x)
	return first == f(x)
}

// What is returned
// @Verif ensures result.size == 3 && result.run != nil && is_pure(result.run)
make_op :: proc() -> Op { return {read, 3} }

// @Verif ensures result == 2
with_a_made_one :: proc() -> int {
	o := make_op()
	a := []int{2}
	_ = o.run(a)
	return a[0]
}

// For any type. A caller with a T that somebody can write to has to know that f doesn't.
// @Verif ensures true
apply :: proc(f: proc(x: $T) -> int, x: T) -> int { return f(x) }

// @Verif requires f != nil && is_pure(f) && len(a) > 0
// @Verif ensures result == old(a[0])
apply_to_a_slice :: proc(f: proc(a: []int) -> int, a: []int) -> int {
	_ = apply(f, a)
	return a[0]
}

// The types are those of the procedure.
// @Verif ensures result == f(x)
value_of :: proc(f: proc(x: $T) -> $R, x: T) -> R { return f(x) }

is_small :: proc(x: u8) -> bool { return x < 9 }

// @Verif ensures result
value_of_small :: proc() -> bool { return value_of(is_small, 3) }

run_unknown :: proc() {
	assert(is_nil(nil) && copy_is_nil(nil) && apply_a_copy_if(nil, 3) == 3)
	assert(it_reads(read) == 2 && it_reads_twice(read) && member_reads({read, 1}) == 2 && it_reads_a_box(peek) == 2 && only_if_it_reads(read) == 2)
	assert(once_with_read() == 2 && called_by_a_pred_with_read() == 2 && with_a_made_one() == 2)
	assert(apply_to_a_slice(read, {2}) == 2 && value_of_small())
	same :: proc(x: int) -> int { return x }
	assert(twice(same, 2) && it_changes_nothing(read, {2}) == 2 && twice_if_positive(same, 1))
}
