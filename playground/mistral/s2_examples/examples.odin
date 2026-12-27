package s2_examples

// S2: small programs, each with one typical mistake and the contract that the
// correct program would satisfy. odin-prover has to find the input.

/* @Verif
exact_sum :: pred(a: []int, n: int) -> int { 0 if n <= 0 else exact_sum(a, n - 1) + a[n - 1] }
fact :: pred(n: int) -> int { 1 if n <= 0 else n * fact(n - 1) }
positive_count :: pred(a: []int, n: int) -> int { 0 if n <= 0 else positive_count(a, n - 1) + (1 if a[n - 1] > 0 else 0) }
*/

// Off by one: the last element is left out.
// @Verif requires 0 <= n && n <= len(a)
// @Verif ensures result == exact_sum(a, n)
sum_first_n :: proc(a: []int, n: int) -> (result: int) {
	for i in 0 ..< n - 1 {
		result += a[i]
	}
	return
}

// Wrong start: the first element is left out.
// @Verif requires 0 <= n && n <= len(a)
// @Verif ensures result == exact_sum(a, n)
sum_from_one :: proc(a: []int, n: int) -> (result: int) {
	for i in 1 ..< n {
		result += a[i]
	}
	return
}

// '<' where '<=' is needed: zero is not counted.
// @Verif requires 0 <= n && n <= len(a)
// @Verif ensures result == positive_count(a, n)
count_positive :: proc(a: []int, n: int) -> (result: int) {
	for i in 0 ..< n {
		if a[i] >= 0 do result += 1
	}
	return
}

// The forgotten case: it starts at one, so zero is not a factorial.
// @Verif requires 0 <= n && n <= 12
// @Verif ensures result == fact(n)
factorial :: proc(n: int) -> (result: int) {
	result = 1
	for i in 1 ..< n {
		result *= i
	}
	return
}

// One too many: it counts everything up to x, not only what is equal.
// @Verif requires 0 <= n && n <= len(a)
// @Verif ensures result == count_equal(a, x, 0, n)
count_x :: proc(a: []int, x, n: int) -> (result: int) {
	for i in 0 ..< n {
		if a[i] <= x do result += 1
	}
	return
}

// A branch that is never taken.
// @Verif ensures result >= a && result >= b
max_of_two :: proc(a, b: int) -> (result: int) {
	if a > b do result = a
	return
}

// The comparison is the wrong way round.
// @Verif ensures result <= a && result <= b
min_of_two :: proc(a, b: int) -> (result: int) {
	result = a
	if a > b do result = a
	return
}

// The forgotten case: the smallest int has no positive counterpart.
// @Verif ensures result >= 0 && (result == x || result == -x)
absolute :: proc(x: int) -> (result: int) {
	if x < 0 do return -x
	return x
}

// The overflow is in the sum before the division.
// @Verif ensures a <= b ==> a <= result && result <= b
// @Verif ensures b <= a ==> b <= result && result <= a
average :: proc(a, b: int) -> (result: int) {
	return (a + b) / 2
}

// The upper bound is never checked.
// @Verif ensures lo <= result && result <= hi
clamp :: proc(x, lo, hi: int) -> (result: int) {
	if x < lo do return lo
	return x
}

/* @Verif
power_of :: pred(x, n: int) -> int { 1 if n <= 0 else x * power_of(x, n - 1) }
*/

// '<' where '<=' is needed: two equal neighbours are said to be unsorted.
// @Verif ensures is_sorted(a) ==> result
sorted_check :: proc(a: []int) -> (result: bool) {
	result = true
	for i in 0 ..< len(a) - 1 {
		if a[i] >= a[i + 1] do result = false
	}
	return
}

// The first element is never looked at.
// @Verif ensures result == -1 ==> forall i in 0 ..< len(a) :: a[i] != x
first_index :: proc(a: []int, x: int) -> (result: int) {
	result = -1
	for i in 1 ..< len(a) {
		if a[i] == x do return i
	}
	return
}

// The update uses the new a when the old one is needed.
// @Verif requires a > 0 && b > 0
// @Verif ensures a % result == 0 && b % result == 0
greatest_common_divisor :: proc(a, b: int) -> (result: int) {
	result = a
	rest := b
	for rest != 0 {
		result = rest
		rest = result % rest
	}
	return
}

// The forgotten case: the power of zero.
// @Verif requires 0 <= n && n <= 3
// @Verif ensures result == power_of(x, n)
power :: proc(x, n: int) -> (result: int) {
	result = x
	for i in 0 ..< n {
		result *= x
	}
	return
}

// Zero has one digit, but the loop never runs for it.
// @Verif ensures result >= 1
digits :: proc(n: int) -> (result: int) {
	m := n
	for m > 0 {
		m /= 10
		result += 1
	}
	return
}

// The multiplication is done before the division.
// @Verif requires n >= 0
// @Verif ensures result >= 0
triangular :: proc(n: int) -> (result: int) {
	return n * (n + 1) / 2
}

// The remainder of a negative number is negative too.
// @Verif ensures result == (x % 2 != 0)
is_odd :: proc(x: int) -> (result: bool) {
	return x % 2 == 1
}

// Odin divides towards zero, not towards minus infinity.
// @Verif requires b > 0
// @Verif ensures result * b <= a && a < (result + 1) * b
floor_division :: proc(a, b: int) -> (result: int) {
	return a / b
}

// The remainder has the sign of the left side.
// @Verif requires b > 0
// @Verif ensures 0 <= result && result < b
modulo_is_positive :: proc(a, b: int) -> (result: int) {
	return a % b
}

// A negative index stays negative.
// @Verif requires n > 0
// @Verif ensures 0 <= result && result < n
wrap_index :: proc(i, n: int) -> (result: int) {
	return i % n
}

/* @Verif
product_of :: pred(a: []int, n: int) -> int { 1 if n <= 0 else product_of(a, n - 1) * a[n - 1] }
count_above :: pred(a: []int, x, n: int) -> int { 0 if n <= 0 else count_above(a, x, n - 1) + (1 if a[n - 1] > x else 0) }
*/

// The neutral element of a product is one, not zero.
// @Verif requires 0 <= n && n <= len(a)
// @Verif ensures result == product_of(a, n)
product :: proc(a: []int, n: int) -> (result: int) {
	for i in 0 ..< n {
		result *= a[i]
	}
	return
}

// The first write destroys what the second one needs.
// @Verif requires 0 <= i && i < len(a) && 0 <= j && j < len(a)
// @Verif ensures a[i] == old(a[j]) && a[j] == old(a[i])
swap_without_temporary :: proc(a: []int, i, j: int) {
	a[i] = a[j]
	a[j] = a[i]
}

// The last element is never put in its place.
// @Verif requires len(a) > 0
// @Verif ensures is_sorted(a)
insertion_sort_last :: proc(a: []int) {
	for i := 1; i < len(a) - 1; i += 1 {
		j := i
		for j > 0 && a[j - 1] > a[j] {
			a[j - 1], a[j] = a[j], a[j - 1]
			j -= 1
		}
	}
}

// One too many: the element after the last one is written.
// @Verif requires n < len(b) && n <= len(a) && is_disjoint(a, b)
// @Verif ensures forall k in 0 ..< n :: b[k] == a[k]
copy_prefix :: proc(a, b: []int, n: int) {
	for i in 0 ..= n {
		b[i] = a[i]
	}
}

// The last of the largest, but the first one was promised.
// @Verif requires len(a) > 0
// @Verif ensures forall k in 0 ..< result :: a[k] < a[result]
max_index_first :: proc(a: []int) -> (result: int) {
	for i in 1 ..< len(a) {
		if a[i] >= a[result] do result = i
	}
	return
}

// Nothing found is reported as an index one past the end.
// @Verif ensures (forall i in 0 ..< len(a) :: a[i] != x) ==> result == -1
search :: proc(a: []int, x: int) -> (result: int) {
	for i in 0 ..< len(a) {
		if a[i] == x do return i
	}
	return len(a)
}

// One is positive too.
// @Verif requires 0 <= n && n <= len(a)
// @Verif ensures result == count_above(a, 0, n)
sum_of_positives :: proc(a: []int, n: int) -> (result: int) {
	for i in 0 ..< n {
		if a[i] > 1 do result += a[i]
	}
	return
}

// Equal to x is not above x.
// @Verif requires 0 <= n && n <= len(a)
// @Verif ensures result == count_above(a, x, n)
count_strictly_above :: proc(a: []int, x, n: int) -> (result: int) {
	for i in 0 ..< n {
		if a[i] >= x do result += 1
	}
	return
}

// The first equal element is stepped over.
// @Verif requires is_sorted(a)
// @Verif ensures (exists i in 0 ..< len(a) :: a[i] == x) ==> result < len(a) && a[result] == x
first_equal :: proc(a: []int, x: int) -> (result: int) {
	low, high := 0, len(a)
	for low < high {
		middle := (low + high) / 2
		if a[middle] <= x {
			low = middle + 1
		} else {
			high = middle
		}
	}
	return low
}

// The sum is taken before the division, and it overflows.
// @Verif requires len(a) > 0 && forall i in 0 ..< len(a) :: a[i] >= 0
// @Verif ensures result >= 0
average_of :: proc(a: []int) -> (result: int) {
	total := 0
	for x in a do total += x
	return total / len(a)
}
