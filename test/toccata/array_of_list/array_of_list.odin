package array_of_list

List :: struct($T: typeid) {
	first: T,
	next: ^List(T),
}

/* @Verif
size :: func(l: ^List($T)) -> Nat { 0 if l == nil else 1 + size(l.next) }
nth :: func(l: ^List($T), i: Zahl) -> T { l.first if i <= 0 else nth(l.next, i - 1) }
*/

// @Verif ensures result == size(l)
length :: proc(l: ^List($T)) -> int { return 0 if l == nil else 1 + length(l.next) }

// @Verif ensures len(result) == size(l) && forall i in 0..<len(result) :: result[i] == nth(l, i)
array_of_list :: proc(l: ^List($T)) -> []T {
	a := make([]T, length(l))
	i := 0
	for rest := l; rest != nil; rest = rest.next {
		a[i] = rest.first
		i += 1
	}
	return a
}
