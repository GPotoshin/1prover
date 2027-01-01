package defined

// Every operation in a requires, an ensures or an assert needs a value for all inputs: an index inside, a divisor that isn't 0, a pointer that isn't nil.
// What stands before it in the clause, and what the types say, counts.

Node :: struct { value: int, next: ^Node }
Shape :: union { int, bool }

/* @Verif ensures len(a) > 0 ==> a[0] == a[0] */
first :: proc(a: []int) {}

/* @Verif requires len(a) > 0 && a[0] == 42 ensures result == a[0] */
known :: proc(a: []int) -> int { return a[0] }

/* @Verif requires a[0] == 42 && len(a) > 0 ensures result == 1 */
other_order :: proc(a: []int) -> int { return 1 }

/* @Verif ensures y != 0 ==> x / y == x / y */
divided :: proc(x, y: int) {}

/* @Verif ensures y == 0 || x % y == x % y */
divided_or :: proc(x, y: int) {}

/* @Verif ensures p != nil ==> p.value == p.value */
pointer :: proc(p: ^Node) {}

/* @Verif ensures forall i in 0..<len(a) :: a[i] == a[i] */
all :: proc(a: []int) {}

/* @Verif ensures forall i in 0..<len(a) :: i + 1 < len(a) ==> a[i] == a[i] && a[i+1] == a[i+1] */
all_next :: proc(a: []int) {}

/* @Verif ensures len(a) >= 3 ==> a[1:3] == a[1:3] */
part :: proc(a: []int) {}

/* @Verif requires n >= 0 && n <= len(a) ensures result >= 0 */
loop :: proc(a: []int, n: int) -> int {
	total := 0
	/* @Verif invariant total >= 0 && (i > 0 ==> a[i-1] <= total) */
	for i in 0..<n do total = max(total, a[i])
	return total
}

/* @Verif requires len(a) > 0 ensures a[result] == a[0] */
index :: proc(a: []int) -> int { return 0 }

/* @Verif requires len(a) > 2 ensures old(a)[1] == a[1] ensures old(a[1]) == 5 ==> a[1] == 5 */
olds :: proc(a: []int) {}

/* @Verif ensures result == (len(a) > 0 ? a[0] : 0) */
chosen :: proc(a: []int) -> int { return len(a) > 0 ? a[0] : 0 }
