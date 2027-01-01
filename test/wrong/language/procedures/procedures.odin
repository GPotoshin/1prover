package procedures

// Claims about procedures that are values, and none of them is true.

Order :: struct {
	less: proc(a, b: int) -> bool,
	name: int,
}

up :: proc(a, b: int) -> bool { return a < b }
down :: proc(a, b: int) -> bool { return a > b }

// @Verif ensures result == (x < y)
other_way_wrong :: proc(x, y: int) -> bool {
	less := proc(a, b: int) -> bool { return a > b }
	return less(x, y)
}

// @Verif ensures result == (x < y)
chosen_wrong :: proc(x, y: int, is_up: bool) -> bool {
	less := up
	if !is_up do less = down
	return less(x, y)
}

// Nobody has said that there is one.
// @Verif ensures true
maybe_nil_wrong :: proc(order: Order, a, b: int) -> bool { return order.less(a, b) }

// @Verif ensures true
nil_wrong :: proc(a, b: int) -> bool {
	order: Order
	return order.less(a, b)
}

// @Verif ensures true
apply :: proc(f: proc(x: int) -> int, x: int) -> int { return f(x) }

// @Verif ensures true
nil_argument_wrong :: proc(x: int) -> int { return apply(nil, x) }

// Two of the same type aren't the same.
// @Verif requires a.less != nil && b.less != nil
// @Verif ensures result == b.less(x, y)
another_one_wrong :: proc(a, b: Order, x, y: int) -> bool { return a.less(x, y) }

// @Verif requires order.less != nil
// @Verif ensures result == order.less(y, x)
turned_wrong :: proc(order: Order, x, y: int) -> bool { return order.less(x, y) }

// @Verif ensures result > 0
in_an_array_wrong :: proc(kind: int) -> int {
	operations := [2]proc(a: int) -> int{proc(a: int) -> int { return 1 }, proc(a: int) -> int { return -1 }}
	return operations[kind & 1](kind)
}

Counter :: struct {
	count: int,
	step: proc(c: ^Counter, by: int),
}

// @Verif requires 0 <= c.count && c.count < 1000 && 0 <= by && by < 1000
// @Verif ensures c.count == old(c.count) + by
add_to :: proc(c: ^Counter, by: int) { c.count += by }

// @Verif requires 0 <= c.count && c.count < 1000 && 0 <= by && by < 1000
// @Verif ensures c.count == old(c.count) - by
take_from :: proc(c: ^Counter, by: int) { c.count -= by }

// A call through the value changes the variable.
// @Verif ensures result == 3
unchanged_wrong :: proc() -> int {
	c := Counter{count = 3, step = add_to}
	c->step(4)
	return c.count
}

// What add_to requires it requires here too.
// @Verif ensures true
requires_wrong :: proc() -> int {
	c := Counter{count = 3000, step = add_to}
	c->step(4)
	return c.count
}

// @Verif ensures result == 12
one_of_two_wrong :: proc(up: bool) -> int {
	c := Counter{count = 10, step = add_to if up else take_from}
	c->step(2)
	return c.count
}

// It is another one after the first round.
// @Verif requires 0 <= n && n < 10
// @Verif ensures result == 100 + 3 * n
in_a_loop_wrong :: proc(n: int) -> int {
	c := Counter{count = 100, step = add_to}
	for i in 0..<n {
		c->step(3)
		c.step = take_from
	}
	return c.count
}

// It can be any procedure.
// @Verif requires c.step != nil
// @Verif ensures true
unknown_wrong :: proc(c: ^Counter) { c->step(1) }

// A value can't be about what is being proved: f would be what it says because it says so.
// @Verif ensures result == 0
about_itself_wrong :: proc(n: int) -> int {
	f := about_itself_wrong
	return f(n)
}
