package procedures

// A procedure is a value: in a variable, in a struct, in an array, as an argument.

Order :: struct {
	less: proc(a, b: int) -> bool,
	name: int,
}

up :: proc(a, b: int) -> bool { return a < b }
down :: proc(a, b: int) -> bool { return a > b }

// @Verif ensures result == (x < y)
without_a_name :: proc(x, y: int) -> bool {
	less := proc(a, b: int) -> bool { return a < b }
	return less(x, y)
}

// @Verif ensures result == (x < y if is_up else x > y)
chosen :: proc(x, y: int, is_up: bool) -> bool {
	less := up
	if !is_up do less = down
	return less(x, y)
}

// @Verif ensures result == (x < y if is_up else x > y)
chosen_at_once :: proc(x, y: int, is_up: bool) -> bool {
	less := up if is_up else down
	return less(x, y)
}

// @Verif ensures result.name == 7 && result.less != nil && result.less(1, 2)
make_order :: proc() -> Order { return Order{less = up, name = 7} }

// @Verif ensures !result
from_another_one :: proc(x: int) -> bool {
	order := make_order()
	order.less = down
	return order.less(x, x)
}

// @Verif requires order.less != nil
// @Verif ensures result == a || result == b
// @Verif ensures result == (a if order.less(a, b) else b)
first_of :: proc(order: Order, a, b: int) -> int {
	if order.less(a, b) do return a
	return b
}

// @Verif ensures result == (a if a < b else b)
smaller_one :: proc(a, b: int) -> int { return first_of({less = up}, a, b) }

// @Verif ensures result == (order.less != nil && order.less(a, b))
if_there_is_one :: proc(order: Order, a, b: int) -> bool { return order.less != nil && order.less(a, b) }

// The one that is there stays the same.
// @Verif requires order.less != nil
// @Verif ensures forall i in 0..<len(a) :: !order.less(a[i], a[result])
// @Verif requires len(a) > 0
// @Verif requires forall x, y, z: int :: !order.less(y, x) && !order.less(z, y) ==> !order.less(z, x)
// @Verif requires forall x: int :: !order.less(x, x)
// @Verif requires forall x, y: int :: order.less(x, y) ==> !order.less(y, x)
// @Verif ensures 0 <= result && result < len(a)
index_of_first :: proc(a: []int, order: Order) -> (result: int) {
	// @Verif invariant 0 <= result && result < len(a)
	// @Verif invariant forall j in 0..<i :: !order.less(a[j], a[result])
	for i in 0..<len(a) do if order.less(a[i], a[result]) do result = i
	return
}

// An array of them
// @Verif requires 0 <= kind && kind < 3
// @Verif ensures result == (a + b if kind == 0 else a - b if kind == 1 else a)
calculate :: proc(kind: int, a, b: i8) -> i8 {
	operations := [3]proc(a, b: i8) -> i8{
		proc(a, b: i8) -> i8 { return a + b },
		proc(a, b: i8) -> i8 { return a - b },
		proc(a, b: i8) -> i8 { return a },
	}
	return operations[kind](a, b)
}

// One that changes what is behind its pointer is a value too, and a call of it does what it does.
Counter :: struct {
	count: int,
	step: proc(c: ^Counter, by: int),
	value: proc(c: Counter) -> int,
}

// @Verif requires 0 <= c.count && c.count < 1000 && 0 <= by && by < 1000
// @Verif ensures c.count == old(c.count) + by
add_to :: proc(c: ^Counter, by: int) { c.count += by }

doubled :: proc(c: Counter) -> int { return c.count % 1000 * 2 }

// @Verif ensures result == 14
arrows :: proc() -> int {
	c := Counter{count = 3, step = add_to, value = doubled}
	c->step(4)
	return c->value()
}

// The same through a pointer
// @Verif ensures result == 9
arrows_of_a_pointer :: proc() -> int {
	c := Counter{step = add_to}
	p := &c
	for i in 0..<3 do p->step(3)
	return c.count
}

// @Verif requires 0 <= n && n < 100
// @Verif ensures result == 3 * n
in_a_loop :: proc(n: int) -> int {
	c := Counter{step = add_to}
	for i in 0..<n do c->step(3)
	return c.count
}

// @Verif requires 0 <= c.count && c.count < 1000 && 0 <= by && by < 1000
// @Verif ensures c.count == old(c.count) - by
take_from :: proc(c: ^Counter, by: int) { c.count -= by }

// If it can be several procedures then the call does what one of them does.
// @Verif ensures result == (12 if up else 8)
one_of_two :: proc(up: bool) -> int {
	c := Counter{count = 10, step = add_to if up else take_from}
	c->step(2)
	return c.count
}

// @Verif requires c.step == add_to && c.count == 5
// @Verif ensures c.count == 6 && c.step == add_to
known_from_a_clause :: proc(c: ^Counter) { c->step(1) }

// As an argument, and nil if the procedure looks for that
// @Verif ensures result == (x if f == nil else f(x))
apply_if :: proc(f: proc(x: int) -> int, x: int) -> int { return x if f == nil else f(x) }

// @Verif ensures result == n
nothing_to_apply :: proc(n: int) -> int { return apply_if(nil, n) }

// @Verif ensures result == 0
something_to_apply :: proc(n: int) -> int { return apply_if(proc(x: int) -> int { return 0 }, n) }

main :: proc() {
	assert(without_a_name(1, 2) && chosen(2, 1, false) && chosen_at_once(1, 2, true))
	assert(from_another_one(3) == false && smaller_one(4, 2) == 2)
	assert(index_of_first({3, 1, 2}, {less = up}) == 1 && index_of_first({3, 1, 2}, {less = down}) == 0)
	assert(calculate(0, 100, 100) == -56 && calculate(1, 3, 5) == -2)
	assert(in_a_loop(4) == 12 && one_of_two(false) == 8)
	assert(arrows() == 14 && arrows_of_a_pointer() == 9)
	assert(nothing_to_apply(5) == 5 && something_to_apply(5) == 0)
	assert(!if_there_is_one({}, 1, 2) && make_order().name == 7)
	run_unknown()
}
