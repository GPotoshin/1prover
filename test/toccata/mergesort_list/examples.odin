package mergesort_list

import "core:fmt"

make_list :: proc(xs: []int) -> ^List(int) {
	head: ^List(int)
	for i := len(xs) - 1; i >= 0; i -= 1 {
		head = new_clone(List(int){xs[i], head})
	}
	return head
}

list_to_slice :: proc(l: ^List(int)) -> []int {
	out := make([dynamic]int, context.temp_allocator)
	for p := l; p != nil; p = p.next do append(&out, p.value)
	return out[:]
}

// odin run test/toccata/mergesort_list
main :: proc() {
	xs := [?]int{5, 2, 8, 1, 9, 1, 3}
	l := make_list(xs[:])

	a := mergesort(l)
	got := list_to_slice(a)
	fmt.println("mergesort:", got)
	assert(len(got) == len(xs))
	for i in 1 ..< len(got) do assert(got[i - 1] <= got[i])

	// the same list through the OCaml-style bottom-up version and through merge of two sorted runs
	b := mergesort_ocaml(l)
	got2 := list_to_slice(b)
	assert(len(got2) == len(xs))
	for i in 1 ..< len(got2) do assert(got2[i - 1] <= got2[i])

	m := merge(make_list([]int{1, 4, 9}), make_list([]int{2, 3, 10}))
	got3 := list_to_slice(m)
	fmt.println("merge:", got3)
	assert(len(got3) == 6)
	assert(got3[0] == 1 && got3[5] == 10)
	for i in 1 ..< len(got3) do assert(got3[i - 1] <= got3[i])

	// empty and singleton
	assert(len(list_to_slice(mergesort(nil))) == 0)
	single := list_to_slice(mergesort(make_list([]int{7})))
	assert(len(single) == 1 && single[0] == 7)
}
