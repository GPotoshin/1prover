// Like wrong.odin, but about what a loop leaves alone, what is right for the rest of it, witnesses, swaps and a forall inside of another.
package wrong

/* @Verif
divides :: pred(d, n: Zahl) -> bool { exists k: Zahl :: n == d * k }
sum_divides_wrong :: lemma(d, a, b: Zahl) { requires divides(d, a + b) ensures divides(d, a) }
double_divides_wrong :: lemma(d, a: Zahl) { requires divides(d, 2 * a) ensures divides(d, a) }
product_divides_wrong :: lemma(d, a, b: Zahl) { requires divides(d, a * b) ensures divides(d, a) || divides(d, b) }
half_wrong :: lemma(n: Zahl) { ensures exists k: Zahl :: n == 2 * k }
both_wrong :: lemma(a, b: Zahl) { requires divides(a, b) && divides(b, a) ensures a == b }
combination_wrong :: lemma(u, v: Zahl) { ensures exists a, b: Zahl :: a * u + b * v == 1 }
swapped_wrong :: lemma(a, b: []int, i, j: int) { requires is_swapped(a, b, i, j) && 0 <= i && i < len(a) && 0 <= j && j < len(a) ensures a[i] == b[i] }
count_wrong :: lemma(a: []int, x: int) { ensures count_equal(a, x, 0, len(a)) < len(a) }
near :: pred(x: int, n: Zahl) -> bool { n >= 0 && forall y: Zahl :: y > n ==> y > x }
near_is :: lemma(a: []int) { requires forall i in 0..<len(a) :: near(a[i], i) ensures forall i in 0..<len(a) :: a[i] <= i }
near_wrong :: lemma(a: []int) { requires forall i in 0..<len(a) - 1 :: near(a[i], i) ensures forall i in 0..<len(a) :: near(a[i], i) }
near2_wrong :: lemma(a: []int) { requires len(a) > 3 && forall i in 1..<len(a) :: near(a[i], i) ensures a[0] < 5 }
near3_wrong :: lemma(a: []int, n: int) { requires forall i in 0..<n :: i < len(a) && near(a[i], i) ensures n <= 0 }
near4_wrong :: lemma(a: []int) { requires len(a) > 3 && forall i in 0..<len(a) :: near(a[i], i) ==> i > 2 ensures near(a[3], 3) }
*/

// @Verif requires len(a) > 3 && forall k in 0..<len(a) :: a[k] == 0
// @Verif ensures a[0] == 0
counter_wrong :: proc(a: []int) { for i in 0..<len(a) do a[i] = 5 }

// @Verif requires len(a) > 3 && forall k in 0..<len(a) :: a[k] == 0
// @Verif ensures a[0] == 0
shadow_wrong :: proc(a: []int) {
	j := 2
	for i in 0..<len(a) {
		j := i
		a[j] = 5
	}
	assert(j == 2)
}

// @Verif requires len(a) > 3 && forall k in 0..<len(a) :: a[k] == 0
// @Verif ensures a[0] == 0
step_wrong :: proc(a: []int) {
	j := 2
	for _ in 0..<2 * len(a) {
		a[j] = 5
		j = 0
	}
}

// @Verif requires len(a) > 3 && forall k in 0..<len(a) :: a[k] == 0
// @Verif ensures a[2] == 0
same_place_wrong :: proc(a: []int, n: int) { for _ in 0..<n do a[2] = 1 }

// @Verif requires len(a) > 3 && forall k in 0..<len(a) :: a[k] == 0
// @Verif ensures a[1] == 0
all_of_them_wrong :: proc(a: []int, n: int) {
	for i in 0..<n {
		a[0] = i
		for &x in a do x = 4
	}
}

// @Verif requires len(a) > 3 && forall k in 0..<len(a) :: a[k] == 0
// @Verif ensures a[1] == 0
call_wrong :: proc(a: []int, n: int) {
	for i in 0..<n {
		a[0] = i
		change(a)
	}
}
// @Verif ensures len(a) == len(old(a))
change :: proc(a: []int) { if len(a) > 1 do a[1] = 4 }

// The outer loop changes all of the rows, one after the other.
// @Verif requires n > 2 && n < 100
// @Verif ensures len(result) == n && result[0] == 0
outer_wrong :: proc(n: int) -> []int {
	all := make([]int, n)
	for i in 0..<n do for _ in 0..<n do all[i] = 7
	return all
}

// @Verif requires u >= 0 && v >= 0
// @Verif ensures result == u
rest_wrong :: proc(u, v: int) -> int {
	u, v := u, v
	for v != 0 do u, v = v, u % v
	return u
}

// @Verif requires n >= 0
// @Verif ensures result == n
early_wrong :: proc(n: int) -> int {
	for i in 0..<n do if i == 3 do return i
	return n
}

// @Verif ensures forall k in 0..<len(a) :: a[k] == old(a)[k]
swap_wrong :: proc(a: []int, i: int) { if 0 < i && i < len(a) do a[i - 1], a[i] = a[i], a[i - 1] }

// @Verif requires len(a) == len(b)
// @Verif ensures result ==> forall k in 0..<len(a) :: a[k] == b[k]
is_same_wrong :: proc(a, b: []int) -> bool {
	for x, i in a do if i > 0 && x != b[i] do return false
	return true
}
