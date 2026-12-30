package tower_of_hanoi

import "core:fmt"

// odin run test/toccata/tower_of_hanoi
//
// Three disks: a holds 3 2 1 (3 at the bottom, the head is the top disk), b and c are empty. Afterwards b holds
// the whole rod and a and c are empty, which is exactly the original's ensures. `move` builds a new cell the way Why3's
// `Cons x b.rod` does, so the rods are compared by their contents and not by their addresses.
main :: proc() {
	a := Tower{rod_of(3)}
	b := Tower{nil}
	c := Tower{nil}

	want := [?]int{3, 2, 1, 0, 0, 0, 0, 0}
	before := contents(a.rod)
	tower_of_hanoi(&a, &b, &c)
	after := contents(b.rod)

	fmt.println("b holds", after, "a =", contents(a.rod), "c =", contents(c.rod))
	assert(after == before)
	for i in 0 ..< 3 do assert(after[i] == want[i])
	for i in 3 ..< 8 do assert(after[i] == 0)
	assert(count(b.rod) == 3)
	assert(a.rod == nil && c.rod == nil)
}

rod_of :: proc(n: int) -> ^Disk {
	rod: ^Disk = nil
	for i := n; i > 0; i -= 1 do rod = new_clone(Disk{i, rod})
	return rod
}

// contents reads a rod from the bottom up; count is length, the library list function the original uses.
contents :: proc(r: ^Disk) -> [8]int {
	got: [8]int
	n := count(r)
	assert(n <= len(got))
	for d := r; d != nil; d = d.next {
		n -= 1
		got[n] = d.value
	}
	return got
}

count :: proc(r: ^Disk) -> int {
	n := 0
	for d := r; d != nil; d = d.next do n += 1
	return n
}
