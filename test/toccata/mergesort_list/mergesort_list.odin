package mergesort_list

/*
Mergesort over linked lists, Why3 gallery entry `mergesort_list`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/mergesort_list.en.html).

The Why3 file is Elt / Merge / EfficientMerge / Mergesort / OCamlMergesort. The programs of all five are
here. The recursive predicate `take` defines the prefix and `take_all` handles the full length.
The merge contracts add occurrence counts for the two inputs. The lemma `count_append` connects
these sums to the permutation of the concatenation. The reverse accumulator has its own order
lemma so the proof can follow the recursion on list tails.

Why3's `list elt` is `^List(int)` here, `permut l1 l2` is "the same count of every value", and
`sorted` is "every element is at most the next one".
*/

List :: struct($T: typeid) {
	value: T,
	next:  ^List(T),
}

/* @Verif
length :: func(l: ^List(int)) -> Nat { 0 if l == nil else 1 + length(l.next) }

append :: func(l1, l2: ^List(int)) -> ^List(int) {
	l2 if l1 == nil else &List(int){l1.value, append(l1.next, l2)}
}

reverse :: func(l: ^List(int)) -> ^List(int) {
	rev_append(l, nil)
}

rev_append :: func(l1, l2: ^List(int)) -> ^List(int) {
	l2 if l1 == nil else rev_append(l1.next, &List(int){l1.value, l2})
}

count_of :: func(x: int, l: ^List(int)) -> Nat {
	0 if l == nil else (1 if l.value == x else 0) + count_of(x, l.next)
}

mem :: pred(x: int, l: ^List(int)) -> bool { l != nil && (l.value == x || mem(x, l.next)) }

sorted :: pred(l: ^List(int)) -> bool {
	l == nil || l.next == nil || (l.value <= l.next.value && sorted(l.next))
}

// Read a descending run in place. Only the two heads have to be
// compared to extend the accumulator by another node.
descending :: pred(l: ^List(int)) -> bool {
	l == nil || l.next == nil || (l.value >= l.next.value && descending(l.next))
}
before :: pred(l, r: ^List(int)) -> bool { l == nil || r == nil || l.value <= r.value }

reverse_order :: lemma(l, r: ^List(int)) {
	requires descending(l) && sorted(r) && before(l, r)
	ensures sorted(rev_append(l, r))
	decreases l
}

// Counting the two inputs separately avoids constructing a ghost list
// at every merge and split. This lemma proves equivalence to append.
count_append :: lemma(x: int, l1, l2: ^List(int)) {
	ensures count_of(x, append(l1, l2)) == count_of(x, l1) + count_of(x, l2)
	decreases l1
}

permut :: pred(l1, l2: ^List(int)) -> bool { forall x: int :: count_of(x, l1) == count_of(x, l2) }

// the first n elements, which Why3 leaves as an axiomatic `prefix`
take :: func(n: Zahl, l: ^List(int)) -> ^List(int) {
	decreases n
	nil if n <= 0 || l == nil else &List(int){l.value, take(n - 1, l.next)}
}
take_all :: lemma(l: ^List(int)) { ensures take(length(l), l) == l decreases l }
*/

/* @Verif
decreases l1
ensures descending(l1) && sorted(l2) && before(l1, l2) ==> sorted(result)
ensures sorted(l1) && descending(l2) && before(l2, l1) ==> descending(result)
ensures forall x: int :: count_of(x, result) == count_of(x, l1) + count_of(x, l2)
*/
rev_append_list :: proc(l1, l2: ^List(int)) -> ^List(int) {
	if l1 == nil do return l2
	return rev_append_list(l1.next, new_clone(List(int){l1.value, l2}))
}

// @Verif requires length(l) <= max(int)
// @Verif ensures result == length(l)
list_length :: proc(l: ^List(int)) -> int {
	n := 0
	// @Verif invariant 0 <= n && n + length(p) == length(l)
	// @Verif decreases length(p)
	for p := l; p != nil; p = p.next do n += 1
	return n
}

// ---------------------------------------------------------------- module Merge

/* @Verif
requires sorted(l1) && sorted(l2)
decreases length(l1) + length(l2)
ensures sorted(result)
ensures forall x: int :: count_of(x, result) == count_of(x, l1) + count_of(x, l2)
ensures l1 == nil ==> result == l2
ensures l2 == nil ==> result == l1
ensures l1 != nil && l2 != nil ==> result != nil && result.value == min(l1.value, l2.value)
*/
merge :: proc(l1, l2: ^List(int)) -> ^List(int) {
	if l1 == nil do return l2
	if l2 == nil do return l1
	if l1.value <= l2.value {
		return new_clone(List(int){l1.value, merge(l1.next, l2)})
	}
	return new_clone(List(int){l2.value, merge(l1, l2.next)})
}

// -------------------------------------------------------- module EfficientMerge

/* @Verif
requires descending(acc) && sorted(l1) && sorted(l2)
requires before(acc, l1)
requires before(acc, l2)
decreases length(l1) + length(l2)
ensures sorted(result)
ensures forall x: int :: count_of(x, result) == count_of(x, acc) + count_of(x, l1) + count_of(x, l2)
*/
merge_aux :: proc(acc, l1, l2: ^List(int)) -> ^List(int) {
	if l1 == nil do return rev_append_list(acc, l2)
	if l2 == nil do return rev_append_list(acc, l1)
	if l1.value <= l2.value {
		return merge_aux(new_clone(List(int){l1.value, acc}), l1.next, l2)
	}
	return merge_aux(new_clone(List(int){l2.value, acc}), l1, l2.next)
}

/* @Verif
requires sorted(l1) && sorted(l2)
ensures sorted(result)
ensures forall x: int :: count_of(x, result) == count_of(x, l1) + count_of(x, l2)
*/
merge_eff :: proc(l1, l2: ^List(int)) -> ^List(int) {
	return merge_aux(nil, l1, l2)
}

// ---------------------------------------------------------- module Mergesort

/* @Verif
requires length(l0) >= 2
ensures 1 <= length(r1) && 1 <= length(r2) && length(r1) + length(r2) == length(l0)
ensures forall x: int :: count_of(x, l0) == count_of(x, r1) + count_of(x, r2)
*/
split :: proc(l0: ^List(int)) -> (r1: ^List(int), r2: ^List(int)) {
	return split_aux(nil, nil, l0)
}

/* @Verif
requires length(l2) == length(l1) || length(l2) == length(l1) + 1
decreases length(l)
ensures length(r1) + length(r2) == length(l1) + length(l2) + length(l)
ensures (length(r2) == length(r1) || length(r2) == length(r1) + 1)
ensures forall x: int :: count_of(x, r1) + count_of(x, r2) == count_of(x, l1) + count_of(x, l2) + count_of(x, l)
*/
split_aux :: proc(l1, l2, l: ^List(int)) -> (r1: ^List(int), r2: ^List(int)) {
	if l == nil do return l1, l2
	return split_aux(l2, new_clone(List(int){l.value, l1}), l.next)
}

/* @Verif
decreases length(l)
ensures sorted(result) && permut(result, l)
*/
mergesort :: proc(l: ^List(int)) -> ^List(int) {
	if l == nil || l.next == nil do return l
	l1, l2 := split(l)
	a, b := mergesort(l1), mergesort(l2)
	return merge(a, b)
}

// ----------------------------------------------------- module OCamlMergesort

/* @Verif
requires descending(accu) && sorted(l1) && sorted(l2)
requires before(accu, l1)
requires before(accu, l2)
decreases length(l1) + length(l2)
ensures descending(result)
ensures sorted(reverse(result))
ensures forall x: int :: count_of(x, result) == count_of(x, accu) + count_of(x, l1) + count_of(x, l2)
*/
rev_merge :: proc(l1, l2, accu: ^List(int)) -> ^List(int) {
	if l1 == nil do return rev_append_list(l2, accu)
	if l2 == nil do return rev_append_list(l1, accu)
	if l1.value <= l2.value {
		return rev_merge(l1.next, l2, new_clone(List(int){l1.value, accu}))
	}
	return rev_merge(l1, l2.next, new_clone(List(int){l2.value, accu}))
}

/* @Verif
requires sorted(accu) && descending(l1) && descending(l2)
requires before(l1, accu)
requires before(l2, accu)
decreases length(l1) + length(l2)
ensures sorted(result)
ensures forall x: int :: count_of(x, result) == count_of(x, accu) + count_of(x, l1) + count_of(x, l2)
*/
rev_merge_rev :: proc(l1, l2, accu: ^List(int)) -> ^List(int) {
	if l1 == nil do return rev_append_list(l2, accu)
	if l2 == nil do return rev_append_list(l1, accu)
	if !(l1.value <= l2.value) {
		return rev_merge_rev(l1.next, l2, new_clone(List(int){l1.value, accu}))
	}
	return rev_merge_rev(l1, l2.next, new_clone(List(int){l2.value, accu}))
}

// everything after the first n elements
/* @Verif
requires 0 <= n && n <= length(l)
decreases n
ensures l == append(take(n, l), result)
ensures length(result) == length(l) - n
ensures forall k in n..=length(l), x: int :: count_of(x, take(k, l)) == count_of(x, take(n, l)) + count_of(x, take(k - n, result))
*/
chop :: proc(n: int, l: ^List(int)) -> (result: ^List(int)) {
	if n == 0 do return l
	return chop(n - 1, l.next)
}

/* @Verif
requires 0 <= n && n <= length(l)
decreases n
ensures sorted(result)
ensures permut(result, take(n, l))
*/
sort :: proc(n: int, l: ^List(int)) -> ^List(int) {
	// Why3 writes `requires { 2 <= n }`, but `sort 3 l` then calls `rev_sort 1 l`, which is outside
	// that precondition: the gallery program cannot run on a three-element list. The first two are the
	// steps the original leaves out; they also cut `l` down to the n elements that are wanted, which
	// the original's `prefix n l` would have done.
	if n <= 0 do return nil
	if n == 1 do return new_clone(List(int){l.value, nil})
	if n == 2 {
		if l.value <= l.next.value {
			return new_clone(List(int){l.value, new_clone(List(int){l.next.value, nil})})
		}
		return new_clone(List(int){l.next.value, new_clone(List(int){l.value, nil})})
	}
	n1 := n / 2
	n2 := n - n1
	l2 := chop(n1, l)
	// @Verif assert forall x: int :: count_of(x, take(n, l)) == count_of(x, take(n1, l)) + count_of(x, take(n2, l2))
	return rev_merge_rev(rev_sort(n1, l), rev_sort(n2, l2), nil)
}

/* @Verif
requires 0 <= n && n <= length(l)
decreases n
ensures descending(result)
ensures sorted(reverse(result))
ensures permut(result, take(n, l))
*/
rev_sort :: proc(n: int, l: ^List(int)) -> ^List(int) {
	if n <= 0 do return nil
	if n == 1 do return new_clone(List(int){l.value, nil})
	if n == 2 {
		if !(l.value <= l.next.value) {
			return new_clone(List(int){l.value, new_clone(List(int){l.next.value, nil})})
		}
		return new_clone(List(int){l.next.value, new_clone(List(int){l.value, nil})})
	}
	n1 := n / 2
	n2 := n - n1
	l2 := chop(n1, l)
	// @Verif assert forall x: int :: count_of(x, take(n, l)) == count_of(x, take(n1, l)) + count_of(x, take(n2, l2))
	return rev_merge(sort(n1, l), sort(n2, l2), nil)
}

/* @Verif
requires length(l) <= max(int)
ensures sorted(result) && permut(result, l)
*/
mergesort_ocaml :: proc(l: ^List(int)) -> ^List(int) {
	n := list_length(l)
	// @Verif use take_all(l)
	if n < 2 do return l
	return sort(n, l)
}
