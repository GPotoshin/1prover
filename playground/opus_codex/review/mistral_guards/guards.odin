package mistral_guards

// ---- slice fields in read-only records ----

Record :: struct {
	values: []int,
	count:  int,
}

Fixed :: struct {
	values: [4]int,
	count:  int,
}

// @Verif requires bag.count >= 0
// @Verif ensures result == bag.count
count_of :: proc(bag: Record) -> (result: int) { result = bag.count; return }

// @Verif requires bag != nil && bag.count >= 0
// @Verif ensures result == bag.count
count_of_pointer :: proc(bag: ^Record) -> (result: int) { result = bag.count; return }

// @Verif requires len(dst) > 0 && bag.count >= 0
// @Verif ensures dst[0] == bag.count
write_count :: proc(dst: []int, bag: Record) { dst[0] = bag.count }

// @Verif requires fixed.count >= 0
// @Verif ensures result == fixed.count
count_of_fixed :: proc(fixed: Fixed) -> (result: int) { result = fixed.count; return }

// @Verif requires fixed.count >= 1
// @Verif ensures result == fixed.values[0]
first_of_fixed :: proc(fixed: Fixed) -> (result: int) { result = fixed.values[0]; return }

// ---- general interval containment ----

Interval :: struct {
	lo, hi: int, // [lo, hi)
}

// @Verif ensures result == (i.lo <= x && x < i.hi)
contains :: proc(i: Interval, x: int) -> (result: bool) { result = i.lo <= x && x < i.hi; return }

// @Verif ensures result == (outer.lo <= inner.lo && inner.hi <= outer.hi)
within :: proc(outer, inner: Interval) -> (result: bool) { result = outer.lo <= inner.lo && inner.hi <= outer.hi; return }

// @Verif requires within(a, b) && within(b, c)
// @Verif ensures within(a, c)
transitive :: proc(a, b, c: Interval) {}

// @Verif requires within(outer, inner) && contains(inner, x)
// @Verif ensures contains(outer, x)
inherits :: proc(outer, inner: Interval, x: int) {}

// @Verif requires contains(i, x) && x + 1 < i.hi
// @Verif ensures contains(i, x + 1)
next_is_inside :: proc(i: Interval, x: int) {}

// @Verif requires within(j, i) && contains(i, x)
// @Verif ensures contains(j, x)
grows :: proc(i, j: Interval, x: int) {}

// @Verif requires lo <= hi
// @Verif ensures within(Interval{lo, hi}, Interval{lo, hi})
walk_range :: proc(lo, hi: int) {
	// @Verif invariant within(Interval{lo, hi}, Interval{lo, i})
	for i in lo ..< hi {
		assert(contains(Interval{lo, hi}, i))
	}
}

// @Verif requires 0 <= n && n <= 1000000000
// @Verif ensures result == n * (n + 1) / 2
triangle :: proc(n: int) -> (result: int) {
	// @Verif invariant 0 <= i && i <= n
	// @Verif invariant result == i * (i + 1) / 2
	for i in 0 ..< n {
		result += i + 1
	}
	return
}

// @Verif requires i.lo <= i.hi
// @Verif ensures result >= 0
length_wrong :: proc(i: Interval) -> (result: int) { result = i.hi - i.lo; return }

// @Verif requires bag.count >= 1
// @Verif ensures result >= 0
first_of_record :: proc(bag: Record) -> (result: int) { result = bag.values[0]; return }

main :: proc() {
	check_boundaries()
	values := []int{7, 8, 9}
	bag := Record{values = values, count = 3}
	assert(count_of(bag) == 3)
	assert(count_of_pointer(&bag) == 3)
	dst := make([]int, 1)
	write_count(dst, bag)
	assert(dst[0] == 3)
	fixed := Fixed{values = {4, 5, 6, 7}, count = 4}
	assert(count_of_fixed(fixed) == 4 && first_of_fixed(fixed) == 4)

	outer := Interval{lo = 0, hi = 10}
	inner := Interval{lo = 2, hi = 5}
	assert(within(outer, inner) && !within(inner, outer))
	assert(contains(outer, 0) && !contains(outer, 10))
	transitive(outer, inner, Interval{lo = 3, hi = 4})
	inherits(outer, inner, 3)
	next_is_inside(Interval{lo = 0, hi = 3}, 1)
	grows(inner, outer, 3)
	walk_range(0, 5)
	assert(triangle(4) == 10 && triangle(0) == 0)
	assert(first_checked(bag) == 7 && last_checked(&bag) == 9)
	assert(!has_negative(bag) && has_negative(Record{[]int{1, -2}, 0}))
	assert(two_lengths(Twin{[]int{3}, []int{1, 3}}))
	aliased_field(bag, values)
	assert(values[0] == 8)
	assert(field_escape(bag) == 4)
	field_write(bag)
	assert(values[0] == 0)
	assert(length_wrong(Interval{lo = 0, hi = 5}) == 5)
}

// A count in metadata says nothing about the actual length.
// @Verif requires len(bag.values) > 0
// @Verif ensures result == bag.values[0]
first_checked :: proc(bag: Record) -> int { return bag.values[0] }

// @Verif requires bag != nil && len(bag.values) > 0
// @Verif ensures result == bag.values[len(bag.values)-1]
last_checked :: proc(bag: ^Record) -> int { return bag.values[len(bag.values)-1] }

// @Verif ensures result == (exists k in 0..<len(bag.values) :: bag.values[k] < 0)
has_negative :: proc(bag: Record) -> bool {
	// @Verif invariant forall k in 0..<i :: bag.values[k] >= 0
	for n, i in bag.values do if n < 0 do return true
	return false
}

// @Verif requires len(dst) > 0 && len(bag.values) > 0
// @Verif ensures bag.values[0] == old(bag.values[0])
aliased_field :: proc(bag: Record, dst: []int) {
	dst[0] = bag.values[0] + 1
}

// @Verif requires len(bag.values) > 0
// @Verif ensures result == old(bag.values[0])
field_escape :: proc(bag: Record) -> int {
	s := bag.values
	s[0] = 4
	return bag.values[0]
}

// @Verif requires len(bag.values) > 0
// @Verif ensures bag.values[0] == old(bag.values[0])
field_write :: proc(bag: Record) { bag.values[0] = 0 }

Twin :: struct { a, b: []int }

// @Verif requires len(t.a) > 0 && len(t.b) > 0
// @Verif ensures result == (t.a[0] == t.b[len(t.b)-1])
two_lengths :: proc(t: Twin) -> bool { return t.a[0] == t.b[len(t.b)-1] }

// @Verif requires len(t.a) > 0 && len(t.b) == 0
// @Verif ensures result == 0
second_empty :: proc(t: Twin) -> int { return t.b[0] }
