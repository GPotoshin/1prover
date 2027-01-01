package vstte10_search_list

// VSTTE'10, problem 3: searching a linked list (Why3 gallery, examples/vstte10_search_list.mlw). The original returns the
// position of the first zero of the list, or its length when there is none, once with recursion and once with a loop. Its
// `zero_at` and `no_zero` are said here as the distance to the first zero and as "there is no zero", which is the same
// statement about the same list.

List :: struct {
	value: int,
	next:  ^List,
}

/* @Verif
length :: func(l: ^List) -> Nat { 0 if l == nil else 1 + length(l.next) }
has_zero :: pred(l: ^List) -> bool { l != nil && (l.value == 0 || has_zero(l.next)) }
no_zero :: pred(l: ^List) -> bool { l == nil || (l.value != 0 && no_zero(l.next)) }
first_zero :: func(l: ^List) -> Zahl { 0 if l == nil || l.value == 0 else 1 + first_zero(l.next) }
nth :: func(l: ^List, i: int) -> Zahl { 0 if l == nil else (l.value if i <= 0 else nth(l.next, i - 1)) }
*/

/* @Verif
requires 0 <= i && i + length(l) <= 1_000_000_000
decreases length(l)
ensures (has_zero(l) && result == i + first_zero(l)) || (!has_zero(l) && result == i + length(l))
*/
search :: proc(i: int, l: ^List) -> int {
	if l == nil do return i
	if l.value == 0 do return i
	return search(i + 1, l.next)
}

/* @Verif
requires length(l) <= 1_000_000_000
ensures (has_zero(l) && result == first_zero(l)) || (!has_zero(l) && result == length(l))
*/
search_list :: proc(l: ^List) -> int {
	return search(0, l)
}

/* @Verif
ensures (has_zero(l) && result == first_zero(l)) || (!has_zero(l) && result == length(l))
*/
search_loop :: proc(l: ^List) -> int {
	i := 0
	s := l
	/* @Verif
	invariant 0 <= i && i + length(s) == length(l)
	invariant has_zero(s) == has_zero(l)
	decreases length(s)
	*/
	for s != nil && s.value != 0 {
		i += 1
		s = s.next
	}
	return i
}
