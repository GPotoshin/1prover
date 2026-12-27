package own_names

// They have the names of procedures of Odin, but do something else.
max :: proc(a, b: int) -> int { return a if a > b else b }
min :: proc(a, b: int) -> int { return -max(-a, -b) }
append :: proc(a: int) -> int { return a + 1 }
copy :: proc(a: int) -> int { return a }
make :: proc() -> int { return 3 }
clear :: proc() {}
new :: proc(x: int) -> int { return x }

List :: struct { value: int, next: ^List }

// @Verif ensures result >= a && result >= b && (result == a || result == b)
larger :: proc(a, b: int) -> int { return max(a, b) }

// @Verif ensures result <= a && result <= b
smaller_wrong :: proc(a, b: int) -> int { return min(a, b) }

// @Verif ensures result == a[0]
first_wrong :: proc(a: []int) -> int { if len(a) == 0 do return 0; return append(a[0]) }

// @Verif ensures result > 0
length_wrong :: proc(list: ^List) -> int { return 0 if list == nil else copy(list.value) }

// Own procedures with the name of one that never changes anything
delete :: proc(a: []int) { for &x in a do x = 0 }
assert :: proc(a: []int) { if len(a) > 0 do a[0] = 1 }

// @Verif requires len(a) == 3 && a[0] == 5
// @Verif ensures a[0] == 5
own_delete_wrong :: proc(a: []int) {
	for i in 0..<2 do delete(a)
}

// @Verif requires len(a) == 3 && a[0] == 5
// @Verif ensures a[0] == 5
own_assert_wrong :: proc(a: []int) {
	for i in 0..<2 do assert(a)
}
