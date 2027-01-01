package defined

// a[0] == a[0] is a claim about an element that may not be there, so it isn't proved.

Node :: struct { value: int, next: ^Node }
Shape :: union { int, bool }

/* @Verif ensures a[len(a)] == a[len(a)] */
behind_wrong :: proc(a: []int) {}

/* @Verif ensures a[0] == a[0] */
first_wrong :: proc(a: []int) {}

/* @Verif requires a[0] == 42 ensures result == 1 */
in_requires_wrong :: proc(a: []int) -> int { return 1 }

/* @Verif ensures x / y == x / y */
divided_wrong :: proc(x, y: int) {}

/* @Verif ensures p.value == p.value */
pointer_wrong :: proc(p: ^Node) {}

/* @Verif ensures forall i in 0..=len(a) :: a[i] == a[i] */
all_wrong :: proc(a: []int) {}

/* @Verif ensures a[1:3] == a[1:3] */
part_wrong :: proc(a: []int) {}

/* @Verif requires len(a) > 0 ensures a[result] == a[result] */
index_wrong :: proc(a: []int) -> int { return len(a) }

/* @Verif ensures old(a[1]) == old(a[1]) */
olds_wrong :: proc(a: []int) {}
