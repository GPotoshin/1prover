package s2_examples

// Replays the input that odin-prover printed for every WRONG example, in ordinary
// Odin, and evaluates the clause there. A clause that holds in real Odin would
// mean the example was not a counterexample.
//
//   odin run . -- plain      the examples whose arithmetic does not overflow
//   odin run . -- overflow   the four whose arithmetic overflows; every build wraps
//   odin run . -- panic      the one that stops at a bounds check
//
// Overflow wraps in every Odin build (default, -debug, -o:none, -o:speed, -vet),
// so these need no special flags either.

import "core:fmt"
import "core:os"

same :: proc(name: string, got, want: int) {
	fmt.printfln("%-26s returns %d, the clause wants %d  -> %s", name, got, want, "BROKEN" if got != want else "HOLDS")
}

truth :: proc(name: string, clause: bool, values: string) {
	fmt.printfln("%-26s %s: clause is %v  -> %s", name, values, clause, "BROKEN" if !clause else "HOLDS")
}

ref_sum :: proc(a: []int, n: int) -> int { total := 0; for i in 0 ..< n do total += a[i]; return total }
ref_positive :: proc(a: []int, n: int) -> int { total := 0; for i in 0 ..< n do if a[i] > 0 do total += 1; return total }
ref_count_equal :: proc(a: []int, x, n: int) -> int { total := 0; for i in 0 ..< n do if a[i] == x do total += 1; return total }
ref_count_above :: proc(a: []int, x, n: int) -> int { total := 0; for i in 0 ..< n do if a[i] > x do total += 1; return total }
ref_fact :: proc(n: int) -> int { result := 1; for i in 2 ..= n do result *= i; return result }
ref_power :: proc(x, n: int) -> int { result := 1; for _ in 0 ..< n do result *= x; return result }
ref_product :: proc(a: []int, n: int) -> int { result := 1; for i in 0 ..< n do result *= a[i]; return result }

ref_sorted :: proc(a: []int) -> bool {
	for i in 0 ..< len(a) - 1 do if a[i] > a[i + 1] do return false
	return true
}

plain :: proc() {
	{
		a := []int{1}
		same("sum_first_n", sum_first_n(a, 1), ref_sum(a, 1))
	}
	{
		a := []int{1}
		same("sum_from_one", sum_from_one(a, 1), ref_sum(a, 1))
	}
	{
		a := []int{0, 0}
		same("count_positive", count_positive(a, 1), ref_positive(a, 1))
	}
	same("factorial", factorial(2), ref_fact(2))
	{
		a := []int{0, 0, 0}
		same("count_x", count_x(a, 1, 1), ref_count_equal(a, 1, 1))
	}
	{
		got := max_of_two(0, 1)
		truth("max_of_two", got >= 0 && got >= 1, fmt.tprintf("a=0 b=1, returns %d", got))
	}
	{
		got := min_of_two(1, 0)
		truth("min_of_two", got <= 1 && got <= 0, fmt.tprintf("a=1 b=0, returns %d", got))
	}
	{
		x := min(int)
		got := absolute(x)
		truth("absolute", i128(got) >= 0, fmt.tprintf("x=%d, returns %d", x, got))
	}
	{
		got := clamp(1, 0, 0)
		truth("clamp", 0 <= got && got <= 0, fmt.tprintf("x=1 lo=0 hi=0, returns %d", got))
	}
	{
		a := []int{0, 0}
		got := sorted_check(a)
		truth("sorted_check", !ref_sorted(a) || got, fmt.tprintf("a=[0, 0], returns %v", got))
	}
	{
		a := []int{0}
		got := first_index(a, 0)
		differ := true
		for x in a do if x == 0 do differ = false
		truth("first_index", got != -1 || differ, fmt.tprintf("a=[0] x=0, returns %d", got))
	}
	{
		a, b := 1, 2
		got := greatest_common_divisor(a, b)
		truth("gcd", a % got == 0 && b % got == 0, fmt.tprintf("a=%d b=%d, returns %d", a, b, got))
	}
	same("power", power(0, 0), ref_power(0, 0))
	truth("digits", digits(0) >= 1, fmt.tprintf("n=0, returns %d", digits(0)))
	{
		got := is_odd(-5)
		truth("is_odd", got == (-5 % 2 != 0), fmt.tprintf("x=-5, returns %v", got))
	}
	{
		got := floor_division(-1, 2)
		truth("floor_division", got * 2 <= -1 && -1 < (got + 1) * 2, fmt.tprintf("a=-1 b=2, returns %d", got))
	}
	{
		got := modulo_is_positive(-1, 2)
		truth("modulo_is_positive", 0 <= got && got < 2, fmt.tprintf("a=-1 b=2, returns %d", got))
	}
	{
		got := wrap_index(-1, 2)
		truth("wrap_index", 0 <= got && got < 2, fmt.tprintf("i=-1 n=2, returns %d", got))
	}
	{
		a := []int{1}
		same("product", product(a, 0), ref_product(a, 0))
	}
	{
		a := []int{0, 0, 0, 0, 1}
		old_i, old_j := a[4], a[0]
		swap_without_temporary(a, 4, 0)
		truth("swap_without_temporary", a[4] == old_j && a[0] == old_i, fmt.tprintf("a=[0,0,0,0,1] i=4 j=0, then a=%v", a))
	}
	{
		a := []int{1, 0}
		insertion_sort_last(a)
		truth("insertion_sort_last", ref_sorted(a), fmt.tprintf("a=[1, 0], then a=%v", a))
	}
	{
		a := []int{0, 0}
		got := max_index_first(a)
		first := true
		for k in 0 ..< got do if !(a[k] < a[got]) do first = false
		truth("max_index_first", first, fmt.tprintf("a=[0, 0], returns %d", got))
	}
	{
		a := []int{1}
		got := search(a, 0)
		differ := true
		for x in a do if x == 0 do differ = false
		truth("search", !differ || got == -1, fmt.tprintf("a=[1] x=0, returns %d", got))
	}
	{
		a := []int{1}
		same("sum_of_positives", sum_of_positives(a, 1), ref_count_above(a, 0, 1))
	}
	{
		a := []int{1}
		same("count_strictly_above", count_strictly_above(a, 1, 1), ref_count_above(a, 1, 1))
	}
	{
		a := []int{0}
		got := first_equal(a, 0)
		found := false
		for x in a do if x == 0 do found = true
		truth("first_equal", !found || (got < len(a) && got >= 0 && a[got] == 0), fmt.tprintf("a=[0] x=0, returns %d", got))
	}
}

overflow :: proc() {
	{
		got := average(3, max(int))
		truth("average", 3 <= got && got <= max(int), fmt.tprintf("a=3 b=%d, returns %d", max(int), got))
	}
	{
		got := average(max(int), 3)
		truth("average", 3 <= got && got <= max(int), fmt.tprintf("a=%d b=3, returns %d", max(int), got))
	}
	{
		n := 4611686018427387903
		got := triangular(n)
		truth("triangular", got >= 0, fmt.tprintf("n=%d, returns %d", n, got))
	}
	{
		a := []int{1, max(int)}
		got := average_of(a)
		truth("average_of", got >= 0, fmt.tprintf("a=%v, returns %d", a, got))
	}
}

panic_at_bounds :: proc() {
	a := []int{}
	b := []int{0}
	fmt.println("copy_prefix a=[] b=[0] n=0: writing b[0] and a[0]")
	copy_prefix(a, b, 0)
	fmt.println("copy_prefix did not stop")
}

main :: proc() {
	switch {
	case len(os.args) > 1 && os.args[1] == "overflow": overflow()
	case len(os.args) > 1 && os.args[1] == "panic": panic_at_bounds()
	case: plain()
	}
}
