package sorted_list

List :: struct {
	value: int,
	next: ^List,
}

/* @Verif
is_sorted :: pred(l: ^List) -> bool { l == nil || (l.next == nil || l.value <= l.next.value) && is_sorted(l.next) }
is_in :: pred(x: int, l: ^List) -> bool { l != nil && (l.value == x || is_in(x, l.next)) }
*/

// @Verif requires is_sorted(l)
// @Verif ensures result == is_in(x, l)
find :: proc(x: int, l: ^List) -> bool {
	return l != nil && (x == l.value || x > l.value && find(x, l.next))
}

// @Verif requires is_sorted(l)
// @Verif ensures result == is_in(x, l)
find_by_loop :: proc(x: int, l: ^List) -> bool {
	for node := l; node != nil && node.value <= x; node = node.next do if node.value == x do return true
	return false
}
