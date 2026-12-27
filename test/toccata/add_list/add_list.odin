package add_list


/*
A list of integers and floats, summed in two ways, recursively and with a loop. Port of the Why3 example "add_list"
from the Toccata gallery, https://toccata.gitlabpages.inria.fr/toccata/gallery/add_list.en.html, after the Why3 source
https://github.com/kit-ty-kate/why3/blob/master/examples/add_list.mlw.

Why3 sums exact reals, where 3.3 + 1.4 = 4.7. Odin calculates with f64, which rounds, so here 3.3 + 1.4 is
4.699999999999999, and the two ways can even give different float sums. Only the integer sum is claimed formally, and
exactly; the float sum is tested at run time in examples.odin, because odin-prover cannot claim exact-real equality or an error bound
for f64.
*/

// One element of the list, as in the Why3 type `or_integer_float = Integer int | Real real`.
Integer :: struct { value: int }
Floating :: struct { value: f64 }
Or_Integer_Float :: union { Integer, Floating }

List :: struct {
	value: Or_Integer_Float,
	next: ^List,
}

/* @Verif
// What one element adds to the integer sum.
int_of :: pred(v: Or_Integer_Float) -> int {
	switch part in v {
	case Integer:  part.value
	case Floating: 0
	case nil:      0
	}
}
// The integer sum over the whole list. It calculates with int and so overflows exactly when the code does.
add_int :: pred(l: ^List) -> int { 0 if l == nil else int_of(l.value) + add_int(l.next) }
*/

// The recursive sum, as in the Why3 module AddListRec. Only the integer sum is claimed; the float sum is not.
// @Verif ensures si == add_int(l)
sum_rec :: proc(l: ^List) -> (si: int, sf: f64) {
	if l == nil do return 0, 0.0
	a, b := sum_rec(l.next)
	switch v in l.value {
	case Integer:  return v.value + a, b
	case Floating: return a, v.value + b
	}
	return a, b // an element without a value adds nothing
}

// The same sum with a loop, as in the Why3 module AddListImp; its `while True` with a Break exception is a loop over
// the list here. Only the integer sum is claimed; the float sum is not.
// @Verif ensures si == add_int(l)
sum_imp :: proc(l: ^List) -> (si: int, sf: f64) {
	ll := l
	// @Verif invariant si + add_int(ll) == add_int(l)
	for ll != nil {
		switch v in ll.value {
		case Integer:  si += v.value
		case Floating: sf += v.value
		}
		ll = ll.next
	}
	return
}
