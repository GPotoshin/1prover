package coincidence_count_list

List :: struct($T: typeid) {
	value: T,
	next: ^List(T),
}

/* @Verif
is_in :: pred(x: $T, l: ^List(T)) -> bool { l != nil && (l.value == x || is_in(x, l.next)) }
is_first :: pred(x: $T, l: ^List(T), less: proc(a, b: T) -> bool) -> bool { l == nil || less(x, l.value) }
is_increasing :: pred(l: ^List($T), less: proc(a, b: T) -> bool) -> bool { l == nil || is_first(l.value, l.next, less) && is_increasing(l.next, less) }
is_strict_order :: pred(less: proc(a, b: $T) -> bool) -> bool {
	forall a, b, c: T :: !less(a, a) && (a == b || less(a, b) || less(b, a)) && (less(a, b) && less(b, c) ==> less(a, c))
}

first_is_least :: lemma(x: $T, l: ^List(T), less: proc(a, b: T) -> bool) {
	requires is_strict_order(less) && is_increasing(l, less) && is_in(x, l)
	ensures x == l.value || less(l.value, x)
}
*/

// What is in both lists, for any order
// @Verif requires is_strict_order(less) && is_increasing(a, less) && is_increasing(b, less)
// @Verif ensures is_increasing(result, less) && forall x: T :: is_in(x, result) == (is_in(x, a) && is_in(x, b))
coincidences :: proc(a, b: ^List($T), less: proc(a, b: T) -> bool) -> ^List(T) {
	switch {
	case a == nil || b == nil:   return nil
	case less(a.value, b.value): return coincidences(a.next, b, less)
	case less(b.value, a.value): return coincidences(a, b.next, less)
	}
	return new_clone(List(T){a.value, coincidences(a.next, b.next, less)})
}
