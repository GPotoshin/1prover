package cursor_examples

// Two cursors with the same three procedures, one over a list and one over a slice. A loop that uses them doesn't know what is inside.
List :: struct($T: typeid) {
	value: T,
	next:  ^List(T),
}

List_Cursor :: struct($T: typeid) {
	collection: ^List(T),
	to_visit:   ^List(T),
	visited:    int, // so many elements
}

/* @Verif
rest :: func(l: ^List($T), n: Zahl) -> ^List(T) { l if n <= 0 || l == nil else rest(l.next, n - 1) }
sum_of_list :: func(l: ^List(int)) -> Zahl { 0 if l == nil else l.value + sum_of_list(l.next) }
length :: func(l: ^List($T)) -> Nat { 0 if l == nil else 1 + length(l.next) }
is_valid :: pred(c: List_Cursor($T)) -> bool { 0 <= c.visited && c.visited + length(c.to_visit) == length(c.collection) && c.to_visit == rest(c.collection, c.visited) }

one_further :: lemma(l: ^List($T), n: Nat) { requires rest(l, n) != nil ensures rest(l, n + 1) == rest(l, n).next }
*/

// @Verif ensures result == {l, l, 0} && is_valid(result)
start_of_list :: proc(l: ^List($T)) -> List_Cursor(T) { return {l, l, 0} }

// @Verif ensures result == (c.to_visit != nil)
is_more_in_list :: proc(c: List_Cursor($T)) -> bool { return c.to_visit != nil }

// @Verif requires is_valid(c^) && c.to_visit != nil && length(c.collection) <= max(int)
// @Verif ensures is_valid(c^) && c.collection == old(c.collection) && c.visited == old(c.visited) + 1
// @Verif ensures result == old(c.to_visit).value && c.to_visit == old(c.to_visit).next
next_of_list :: proc(c: ^List_Cursor($T)) -> T {
	x := c.to_visit.value
	c.to_visit = c.to_visit.next
	c.visited += 1
	return x
}

// @Verif requires length(l) <= max(int)
// @Verif ensures result == int(sum_of_list(l))
list_sum :: proc(l: ^List(int)) -> int {
	s := 0
	c := start_of_list(l)
	// @Verif invariant is_valid(c) && s == int(sum_of_list(l) - sum_of_list(c.to_visit)) && c.collection == l
	for is_more_in_list(c) do s += next_of_list(&c)
	return s
}
