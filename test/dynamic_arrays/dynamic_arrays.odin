package dynamic_arrays

import "core:slice"

// @Verif requires 0 <= i && i < len(a)
// @Verif ensures len(a) == len(old(a)) - 1
// @Verif ensures forall k in 0..<len(a) :: a[k] == (old(a)[k] if k < i else old(a)[k + 1])
remove :: proc(a: ^[dynamic]int, i: int) { ordered_remove(a, i) }

// @Verif requires 0 <= i && i < len(a)
// @Verif ensures len(a) == len(old(a)) - 1
// @Verif ensures forall k in 0..<len(a) :: k != i ==> a[k] == old(a)[k]
// @Verif ensures i < len(a) ==> a[i] == old(a)[len(old(a)) - 1]
remove_fast :: proc(a: ^[dynamic]int, i: int) { unordered_remove(a, i) }

// @Verif requires 0 <= i && i <= len(a)
// @Verif ensures len(a) == len(old(a)) + 1 && a[i] == x
// @Verif ensures forall k in 0..<len(old(a)) :: old(a)[k] == (a[k] if k < i else a[k + 1])
insert :: proc(a: ^[dynamic]int, i, x: int) { inject_at(a, i, x) }

// @Verif requires 0 <= n && n < 1000
// @Verif ensures len(a) == n
// @Verif ensures forall k in 0..<n :: a[k] == (old(a)[k] if k < len(old(a)) else 0)
make_it :: proc(a: ^[dynamic]int, n: int) { resize(a, n) }

// @Verif requires 0 <= low && low <= high && high <= len(a)
// @Verif ensures len(a) == len(old(a)) - (high - low)
// @Verif ensures forall k in 0..<low :: a[k] == old(a)[k]
// @Verif ensures forall k in low..<len(a) :: a[k] == old(a)[k + high - low]
cut :: proc(a: ^[dynamic]int, low, high: int) { remove_range(a, low, high) }

// @Verif requires len(a) > 0
// @Verif ensures result == old(a)[0] && len(a) == len(old(a)) - 1
// @Verif ensures forall k in 0..<len(a) :: a[k] == old(a)[k + 1]
first :: proc(a: ^[dynamic]int) -> (x: int) { x = pop_front(a); return }

// @Verif ensures result == {1, 7, 3}
a_few :: proc() -> [3]int {
	a := make([dynamic]int, 0, 8)
	defer delete(a)
	reserve(&a, 20)
	append(&a, 1, 2, 2, 3)
	ordered_remove(&a, 1)
	assign_at(&a, 1, 7)
	return {a[0], a[1], len(a)}
}

// @Verif requires 0 <= n && n < 1000
// @Verif ensures result == n
upside_down :: proc(n: int) -> int {
	a: [dynamic]int
	// @Verif invariant len(a) == i && forall j in 0..<i :: a[j] == i - 1 - j
	for i in 0..<n do inject_at(&a, 0, i)
	return len(a)
}

// @Verif ensures result >= len(a)
room :: proc(a: ^[dynamic]int) -> int { return cap(a) }

// @Verif ensures is_permutation(old(a), a)
// @Verif ensures forall i in 1..<len(a) :: a[i - 1] <= a[i]
sorted :: proc(a: []int) { slice.sort(a) }

// @Verif ensures result == 0 + 3 + 2
variadic :: proc() -> int {
	b := [2]int{7, 8}
	return how_many() + how_many(1, 2, 3) + how_many(..b[:])
}

// @Verif ensures result == len(numbers)
how_many :: proc(numbers: ..int) -> int { return len(numbers) }
