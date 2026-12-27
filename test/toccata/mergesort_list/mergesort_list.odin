package mergesort_list

/*
Mergesort over linked lists, Why3 gallery entry `mergesort_list`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/mergesort_list.en.html).

The Why3 file is Elt / Merge / EfficientMerge / Mergesort / OCamlMergesort. The programs of all five are
here. What is not is the proof scaffolding: `let rec lemma prefix_length`, `prefix_append`,
`permut_prefix` and the axiomatic `function prefix int (list 'a)` with `prefix_def1`/`prefix_def2`.
`prefix` is not left uninterpreted — `take` below defines it — and the two `let rec lemma`s are the
inductions that `take`'s own recursion already is.

Why3's `list elt` is `^List(int)` here, `permut l1 l2` is "the same count of every value", and
`sorted` is "every element is at most the next one".
*/

List :: struct($T: typeid) {
	value: T,
	next:  ^List(T),
}

/* @Verif
length :: pred(l: ^List(int)) -> Nat { 0 if l == nil else 1 + length(l.next) }

append :: pred(l1, l2: ^List(int)) -> ^List(int) {
	l2 if l1 == nil else &List(int){l1.value, append(l1.next, l2)}
}

reverse :: pred(l: ^List(int)) -> ^List(int) {
	nil if l == nil else append(reverse(l.next), &List(int){l.value, nil})
}

rev_append :: pred(l1, l2: ^List(int)) -> ^List(int) {
	l2 if l1 == nil else rev_append(l1.next, &List(int){l1.value, l2})
}

count_of :: pred(x: int, l: ^List(int)) -> Nat {
	0 if l == nil else (1 if l.value == x else 0) + count_of(x, l.next)
}

mem :: pred(x: int, l: ^List(int)) -> bool { l != nil && (l.value == x || mem(x, l.next)) }

sorted :: pred(l: ^List(int)) -> bool {
	l == nil || l.next == nil || (l.value <= l.next.value && sorted(l.next))
}

permut :: pred(l1, l2: ^List(int)) -> bool { forall x: Zahl :: count_of(x, l1) == count_of(x, l2) }

// the first n elements, which Why3 leaves as an axiomatic `prefix`
take :: pred(n: Zahl, l: ^List(int)) -> ^List(int) {
	nil if n <= 0 || l == nil else &List(int){l.value, take(n - 1, l.next)}
}
*/

// The pred `length` is what clauses talk about; the body needs a real procedure.
rev_append_list :: proc(l1, l2: ^List(int)) -> ^List(int) {
	if l1 == nil do return l2
	return rev_append_list(l1.next, new_clone(List(int){l1.value, l2}))
}

list_length :: proc(l: ^List(int)) -> int {
	n := 0
	for p := l; p != nil; p = p.next do n += 1
	return n
}

// ---------------------------------------------------------------- module Merge

/* @Verif
requires sorted(l1) && sorted(l2)
decreases length(l1) + length(l2)
ensures sorted(result)
ensures permut(result, append(l1, l2))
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
requires sorted(reverse(acc)) && sorted(l1) && sorted(l2)
requires forall x: Zahl, y: Zahl :: mem(x, acc) && mem(y, l1) ==> x <= y
requires forall x: Zahl, y: Zahl :: mem(x, acc) && mem(y, l2) ==> x <= y
decreases length(l1) + length(l2)
ensures sorted(result)
ensures permut(result, append(append(acc, l1), l2))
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
ensures sorted(result) && permut(result, append(l1, l2))
*/
merge_eff :: proc(l1, l2: ^List(int)) -> ^List(int) {
	return merge_aux(nil, l1, l2)
}

// ---------------------------------------------------------- module Mergesort

/* @Verif
requires length(l0) >= 2
ensures 1 <= length(r1) && 1 <= length(r2) && permut(l0, append(r1, r2)) && length(r1) + length(r2) == length(l0)
*/
split :: proc(l0: ^List(int)) -> (r1: ^List(int), r2: ^List(int)) {
	return split_aux(nil, nil, l0)
}

/* @Verif
requires length(l2) == length(l1) || length(l2) == length(l1) + 1
decreases length(l)
ensures (length(r2) == length(r1) || length(r2) == length(r1) + 1)
ensures permut(append(r1, r2), append(l1, append(l2, l)))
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
	return merge(mergesort(l1), mergesort(l2))
}

// ----------------------------------------------------- module OCamlMergesort

/* @Verif
requires sorted(reverse(accu)) && sorted(l1) && sorted(l2)
requires forall x: Zahl, y: Zahl :: mem(x, accu) && mem(y, l1) ==> x <= y
requires forall x: Zahl, y: Zahl :: mem(x, accu) && mem(y, l2) ==> x <= y
decreases length(l1) + length(l2)
ensures sorted(reverse(result))
ensures permut(result, append(append(accu, l1), l2))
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
requires sorted(accu) && sorted(reverse(l1)) && sorted(reverse(l2))
requires forall x: Zahl, y: Zahl :: mem(x, accu) && mem(y, l1) ==> y <= x
requires forall x: Zahl, y: Zahl :: mem(x, accu) && mem(y, l2) ==> y <= x
decreases length(l1) + length(l2)
ensures sorted(result)
ensures permut(result, append(append(accu, l1), l2))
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
	return rev_merge_rev(rev_sort(n1, l), rev_sort(n2, l2), nil)
}

/* @Verif
requires 0 <= n && n <= length(l)
decreases n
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
	return rev_merge(sort(n1, l), sort(n2, l2), nil)
}

/* @Verif
ensures sorted(result) && permut(result, l)
*/
mergesort_ocaml :: proc(l: ^List(int)) -> ^List(int) {
	n := list_length(l)
	if n < 2 do return l
	return sort(n, l)
}
