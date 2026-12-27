// Everything here that is called _wrong is false. If odin-prover proves one of these then it can prove anything, so that is a bug in odin-prover: 'make wrong' shows them.
//
// Most of them are about a[i:] with an i that isn't in a. Until 26 December 2026 odin-prover believed that every length is one, also in a branch
// that isn't taken, and with that i <= len(a) was true everywhere.
package wrong

/* @Verif
minus_wrong :: lemma(a: []int, i: int) { ensures len(a[i:]) == Zahl(len(a)) - i }
rest_of :: pred(a: []int, i: int) -> int { len(a[i:]) }
inside_wrong :: lemma(a: []int, i: int) { ensures i <= len(a) assert len(a[i:]) >= 0 }
inside2_wrong :: lemma(a: []int, i: int) { ensures i <= len(a) assert len(a[i:]) == Zahl(len(a)) - i }
inside3_wrong :: lemma(a: []int, i: int) { requires len(a[i:]) != 7 ensures i <= len(a) }
inside4_wrong :: lemma(a: []int, i: int) { ensures i <= len(a) || rest_of(a, i) == 3 }
part2_wrong :: lemma(a: []int, i, j: int) { requires len(a[i:j]) != 7 ensures i <= j }
absurd_wrong :: lemma(a: []int) { ensures 1 == 2 assert forall i: int :: len(a[i:]) >= 0 }

nonneg :: lemma(a: []int) { ensures len(a) >= 0 }
nonneg_s :: lemma(s: string) { ensures len(s) >= 0 }
length :: pred(a: []int) -> int { len(a) }
length_s :: pred(s: string) -> int { len(s) }
is_short :: pred(a: []int) -> bool { len(a) <= 1 << 60 && len(a) >= 0 }
total :: pred(a: []int) -> Zahl { 0 if len(a) == 0 else a[0] + total(a[1:]) }
size :: pred(a: []int) -> Nat { 0 if len(a) == 0 else 1 + size(a[1:]) }

by_use_wrong :: lemma(a: []int, i: int) { ensures i <= len(a) use nonneg(a[i:]) }
by_use2_wrong :: lemma(a: []int, i, j: int) { ensures i <= j use nonneg(a[i:j]) }
by_use_s_wrong :: lemma(s: string, i: int) { ensures i <= len(s) use nonneg_s(s[i:]) }
by_pred_wrong :: lemma(a: []int, i: int) { ensures i <= len(a) assert length(a[i:]) >= 0 }
by_pred2_wrong :: lemma(a: []int, i: int) { ensures i <= len(a) assert is_short(a[i:]) }
by_pred3_wrong :: lemma(a: []int, i: int) { requires length(a[i:]) != 5 ensures i <= len(a) }
by_string_wrong :: lemma(s: string, i: int) { ensures i <= len(s) assert len(s[i:]) != 9 || i <= len(s) }
by_string2_wrong :: lemma(s: string, i, j: int) { ensures i <= j assert length_s(s[i:j]) != 9 || i <= j }
by_forall_wrong :: lemma(a: []int) { ensures forall i: int :: i <= len(a) || len(a[i:]) == 4 }
by_end_wrong :: lemma(a: []int, j: int) { ensures j >= 0 assert len(a[:j]) != 9 || j >= 0 }
by_huge_wrong :: lemma(a: []int, j: int) { ensures j <= 1 << 60 assert len(a[:j]) != 9 || j <= 1 << 60 }
by_beyond_wrong :: lemma(a: []int, j: int) { ensures j <= len(a) assert len(a[:j]) != 9 || j <= len(a) }
by_low_wrong :: lemma(a: []int, i: int) { ensures i > min(int) assert len(a[i:]) != 9 || i > min(int) }
by_low2_wrong :: lemma(a: []int, i: int) { requires len(a) > 0 ensures i > min(int) assert len(a[i:]) + 0 != 9 || i > min(int) }
by_zahl_wrong :: lemma(a: []int, i: Zahl) { ensures i <= len(a) assert len(a[i:]) != 9 || i <= len(a) }
by_size_wrong :: lemma(a: []int, i: int) { ensures i <= len(a) assert size(a[i:]) == len(a[i:]) }
by_total_wrong :: lemma(a: []int, i: int) { ensures i <= len(a) assert total(a[i:]) == 0 || i <= len(a) }
by_equal_wrong :: lemma(a, b: []int, i: int) { requires a[i:] == b ensures i <= len(a) }
by_equal2_wrong :: lemma(a: []int, i: int) { ensures i <= len(a) assert a[i:] == a[i:] }

count :: pred(a: []int) -> Nat { len(a) }
next_count :: pred(a: []int) -> Nat { 0 if len(a) == 0 else count(a[1:]) }
count_s :: pred(s: string) -> Nat { len(s) }
next_count_s :: pred(s: string) -> Nat { 0 if s == "" else count_s(s[1:]) }
before :: pred(n: Nat) -> Nat { n }
next_before :: pred(n: Nat) -> Nat { 0 if n == 0 else before(n - 1) }

untaken_wrong :: lemma(a: []int) { ensures len(a) != 0 || next_count(a) == 1 }
untaken_s_wrong :: lemma(s: string) { ensures len(s) != 0 || next_count_s(s) == 1 }
untaken_nat_wrong :: lemma(n: Nat) { ensures n != 0 || next_before(n) == 1 }
guarded_wrong :: lemma(a: []int, i: int) { requires 0 <= i && i <= len(a) ==> count(a[i:]) == 3 ensures i <= len(a) }
guarded2_wrong :: lemma(a: []int, i: int) { ensures i <= len(a) || (i <= len(a) && len(a[i:]) == 3) }

natural :: lemma(n: Nat) { ensures n >= 0 }
small :: lemma(x: u8) { ensures x <= 255 }
half :: pred(n: Nat) -> Nat { n / 2 }
twice :: pred(n: Nat) -> Nat { 2 * n }
chosen :: pred(n: int) -> Nat { half(n - 5) if n > 5 else 0 }
sum :: pred(a: []int, n: int) -> Zahl { 0 if n <= 0 else sum(a, n - 1) + a[n - 1] }
ones :: pred(a: []bool, n: Nat) -> Nat { 0 if n == 0 else ones(a, n - 1) + (1 if a[n - 1] else 0) }

use_nat_wrong :: lemma(z: Zahl) { ensures z >= 0 use natural(z) }
use_nat2_wrong :: lemma(z: Zahl) { ensures z >= 1 use natural(z - 1) }
use_u8_wrong :: lemma(x: int) { ensures x <= 255 use small(u8(x)) }
pred_nat_wrong :: lemma(z: Zahl) { ensures z >= 0 assert half(z) >= 0 }
pred_nat2_wrong :: lemma(z: Zahl) { ensures z >= 0 assert twice(z) != 1 || z >= 0 }
pred_nat3_wrong :: lemma(z: Zahl) { ensures z >= -9 assert twice(z) >= 0 }
chosen_wrong :: lemma(n: int) { ensures n > 4 || chosen(n) == 1 }
ones_wrong :: lemma(a: []bool, z: Zahl) { ensures z >= 0 assert ones(a, z) >= 0 }
ones2_wrong :: lemma(a: []bool, z: Zahl) { requires z == -3 ensures ones(a, z) == 7 }
exists_wrong :: lemma(z: Zahl) { ensures exists n: Nat :: n == z }
forall_wrong :: lemma() { ensures forall n: Nat :: n - 1 >= 0 }
elements_wrong :: lemma(a: []u8, i: int) { ensures 0 <= i assert a[i] <= 255 }
*/

// @Verif ensures i <= len(a)
proc_wrong :: proc(a: []int, i: int) -> int {
	// @Verif assert len(a[i:]) != 7 || i <= len(a)
	return 0
}

// @Verif requires is_short(a[i:]) ensures result
by_requires_wrong :: proc(a: []int, i: int) -> bool { return i <= len(a) }

// The branch with a[i:] says nothing about the other one
// @Verif ensures result
branch_wrong :: proc(a: []int, i: int) -> bool {
	if 0 <= i && i <= len(a) {
		return len(a[i:]) >= 0
	}
	return i < 0
}

// @Verif ensures result >= 0
exact_wrong :: proc(a: []int, i: int) -> int {
	// @Verif assert Zahl(len(a)) - i >= 0
	n := len(a) - i
	if 0 <= i && i <= len(a) do return len(a[i:])
	return n
}

// @Verif ensures result == count(a) || i <= len(a)
in_branch_wrong :: proc(a: []int, i: int) -> int {
	n := 0
	if 0 <= i && i <= len(a) {
		// @Verif assert count(a[i:]) >= 0
		n = len(a[i:])
	}
	return n
}

// @Verif ensures result
loop_wrong :: proc(a: []int, k: int) -> bool {
	total := 0
	for i := 0; i <= len(a); i += 1 {
		total = len(a[i:])
	}
	// @Verif assert len(a[k:]) == Zahl(len(a)) - k
	return k <= len(a)
}

// @Verif ensures result
string_branch_wrong :: proc(s: string, i: int) -> bool {
	if 0 <= i && i <= len(s) {
		t := s[i:]
		return len(t) >= 0
	}
	return i < 0
}

// @Verif ensures result >= 0
pop_wrong :: proc(a: ^[dynamic]int) -> int {
	n := len(a) - 1
	if len(a) > 0 {
		pop(a)
		return len(a)
	}
	return n
}

// @Verif requires len(a) < 100
// @Verif ensures result <= 100
append_wrong :: proc(a: ^[dynamic]int, x: int) -> int {
	n := len(a) + 1
	append(a, x)
	append(a, x)
	return n + 1
}

// @Verif ensures result >= 0
down_wrong :: proc(n: int) -> int {
	i := n
	for ; i > 0; i -= 3 {}
	return i
}

// @Verif ensures result
range_wrong :: proc(lo, hi: int) -> bool {
	last := lo
	for i in lo..<hi do last = i
	return last < hi
}

// @Verif ensures result >= 0
make_wrong :: proc(n: int) -> int {
	if n > 0 {
		a := make([]int, n)
		return len(a)
	}
	return n
}

// @Verif ensures result >= 0
after_part_wrong :: proc(a: []int, i, j: int) -> int {
	if 0 <= i && i <= j && j <= len(a) do return len(a[i:j])
	return j - i
}

// @Verif ensures result
both_wrong :: proc(a: []int, i: int) -> bool {
	n := 0
	if 0 <= i && i <= len(a) do n = len(a[i:])
	// @Verif assert n >= 0
	return i <= len(a)
}

/* @Verif
below :: pred(a: []int, n: Nat) -> Nat { 0 if n == 0 else below(a, n - 1) + (1 if a[n - 1] < 0 else 0) }
*/

// The smallest example of something false is still one.
// @Verif requires 0 <= n && n <= len(a)
// @Verif ensures below(a, n) == 0
smallest_wrong :: proc(a: []int, n: int) -> int { return n }

// @Verif requires 3 <= n && n <= len(a)
// @Verif ensures below(a, n) != 3
smallest2_wrong :: proc(a: []int, n: int) -> int { return n }

// @Verif requires 0 <= n && n <= len(a) && n <= len(s)
// @Verif ensures len(s[:n]) == 0 || below(a, n) == 0
smallest_text_wrong :: proc(a: []int, s: string, n: int) -> int { return n }
