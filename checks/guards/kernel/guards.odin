package kernel_guards

/* @Verif
requires len(a) > 0 && len(c) > 0
requires is_disjoint(a, b)
requires is_disjoint(b, c)
ensures a[0] == old(a[0])
*/
non_transitive :: proc(a, b, c: []int) {
	c[0] = 42
}

first :: proc(a: []int) -> int { return a[0] }

// @Verif requires len(a) > 0 && len(b) > 0
// @Verif ensures result == old(a[0])
observe_after :: proc(a, b: []int) -> int {
	b[0] = 42
	return first(a)
}

// @Verif requires len(a) > 0 && len(b) > 0
// @Verif ensures b[0] == len(a)
length_only :: proc(a, b: []int) {
	b[0] = len(a)
}

// @Verif requires len(a) > 0
// @Verif ensures a[0] == len(a)
aliased :: proc(a: []int) {
	length_only(a, a)
}

Byte :: distinct u8

// @Verif ensures u8(result) == u8(x)
narrow :: proc(x: int) -> Byte { return Byte(x) }

// @Verif requires x == 256
// @Verif ensures u8(result) == 1
narrow_wrong :: proc(x: int) -> Byte { return Byte(x) }

// @Verif ensures result == (0 <= i && i < len(a))
in_range :: proc(a: []int, i: int) -> bool { return uint(i) < len(a) }

// @Verif requires i == -1
// @Verif ensures result
negative_wrong :: proc(a: []int, i: int) -> bool { return uint(i) < len(a) }

// @Verif requires x == min(int)
// @Verif ensures result == 0
mask_wrong :: proc(x: int) -> uint { return uint(x) & (1 << 63) }

Info :: struct { flag: bool }
Envelope :: struct {
	using info: ^Info,
	unused: [dynamic]int,
}

// @Verif requires e != nil && e.info != nil
// @Verif ensures result == e.info.flag
promoted :: proc(e: ^Envelope) -> bool { return e.flag }

// @Verif requires e != nil
// @Verif ensures result == e.flag
missing_check :: proc(e: ^Envelope) -> bool { return e.flag }

Pair :: struct { x, y: int }
mutable := Pair{5, 6}

// @Verif ensures result == 5
mutable_global :: proc() -> int { return mutable.x }

main :: proc() {
	a := []int{1, 2}
	b := []int{3}
	non_transitive(a, b, a)
	assert(a[0] == 42)
	a[0] = 0
	assert(observe_after(a, a) == 42)
	aliased(a)
	assert(a[0] == len(a))
	assert(narrow_wrong(256) == 0 && !negative_wrong(a, -1) && mask_wrong(min(int)) != 0)
	assert(!in_range(a, min(int)) && !in_range(a, max(int)) && in_range(a, 0))
	mutable.x = 7
	assert(mutable_global() == 7)
}
