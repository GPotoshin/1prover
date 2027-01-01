package insertion_sort_list

// Insertion sort on a linked list (Why3 gallery, examples/insertion_sort_list.mlw). The Why3 version is written for any
// ordered type, 'elt' with 'le' and the TotalPreOrder clone; here it is ints with <=. Both procedures recurse on the
// list, which is what their 'variant { l }' says.
//
// The Why3 lemmas about sortedness and permutation come from the list.Sorted and list.Permut clones. Here sorted_list
// folds the order along the list, and permut counts: two lists are the same when every number is in them as often.

List :: struct {
	value: int,
	next:  ^List,
}

/* @Verif
sorted_list :: pred(l: ^List) -> bool { l == nil || (l.next == nil || l.value <= l.next.value) && sorted_list(l.next) }

count_in :: func(x: int, l: ^List) -> Nat { 0 if l == nil else (1 if l.value == x else 0) + count_in(x, l.next) }

cons :: func(x: int, l: ^List) -> ^List { &List{value = x, next = l} }

permut :: pred(a, b: ^List) -> bool { forall x: int :: count_in(x, a) == count_in(x, b) }
*/

/* @Verif
requires sorted_list(l)
ensures sorted_list(result)
ensures permut(result, cons(x, l))
ensures result != nil && result.value == (x if l == nil || x <= l.value else l.value)
decreases l
*/
insert :: proc(x: int, l: ^List) -> ^List {
	// Why3: | Nil -> Cons x Nil | Cons y r -> if le x y then Cons x l else Cons y (insert x r)
	if l == nil do return new_clone(List{value = x, next = nil})
	if x <= l.value do return new_clone(List{value = x, next = l})
	return new_clone(List{value = l.value, next = insert(x, l.next)})
}

/* @Verif
ensures sorted_list(result)
ensures permut(result, l)
decreases l
*/
insertion_sort :: proc(l: ^List) -> ^List {
	// Why3: | Nil -> Nil | Cons x r -> insert x (insertion_sort r)
	if l == nil do return nil
	return insert(l.value, insertion_sort(l.next))
}
