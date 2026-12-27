package verifythis_PrefixSumRec

/*
Parallel prefix sum (upsweep and downsweep), from the Toccata gallery (Why3), module PrefixSumRec.

https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_PrefixSumRec.en.html

`compute_sums` turns an array of a power-of-two length into the array of prefix sums: `upsweep` walks the implicit
binary tree of the array upwards, so that every node holds the sum of its segment, and `downsweep` walks back down,
putting the sum of everything before each node's segment in the root of that segment. Afterwards `a[i]` is the sum of
`a0[0 .. i]`.

Why3 states the tree with the inductive predicate `phase1` and writes each call's contract with `sum (old a) l u`. The
port writes the same sums with the recursive `sum_range`, and the tree shape with `go_left`/`go_right` as Why3 does.
*/

/* @Verif
// The sum a[lo] + ... + a[hi - 1]. It calculates with int and so overflows exactly when the code does.
sum_range :: pred(a: []int, lo, hi: Zahl) -> Zahl {
	0 if lo >= hi else sum_range(a, lo, hi - 1) + a[hi - 1]
}

// 2^k, for the lengths that are powers of two.
pow2 :: pred(k: Zahl) -> Zahl { decreases k  1 if k <= 0 else 2 * pow2(k - 1) }

// Why3's `is_power_of_2`: some k has 2^k = x. An int has at most 63 of them.
is_power_of_2 :: pred(x: Zahl) -> bool { exists k in 0..=62 :: x == pow2(k) }

// Why3's `go_left` and `go_right`: the middles of the two halves.
go_left :: pred(left, right: Zahl) -> Zahl { left - (right - left) / 2 }
go_right :: pred(left, right: Zahl) -> Zahl { right - (right - left) / 2 }

// Why3's `partial_sum`: every index of the segment holds the sum of everything before it.
partial_sum :: pred(a0, a: []int, left, right: Zahl) -> bool {
	forall i in left - (right - left) + 1..<right + 1 :: a[i] == sum_range(a0, 0, i)
}
*/

/* @Verif
// Why3's `upsweep`: the segment (left, right) is summed into its root, by recursion on the two halves.
requires 0 <= left && left < right && right < len(a)
requires -1 <= left - (right - left)
requires is_power_of_2(right - left)
decreases right - left
ensures a[right] == sum_range(old(a), left - (right - left) + 1, right + 1)
ensures forall i in 0..<left - (right - left) + 1 :: a[i] == old(a[i])
ensures forall i in right + 1..<len(a) :: a[i] == old(a[i])
*/
upsweep :: proc(a: []int, left, right: int) {
	space := right - left
	if right > left + 1 {
		upsweep(a, left - space / 2, left)
		upsweep(a, right - space / 2, right)
	}
	a[right] = a[left] + a[right]
}

/* @Verif
// Why3's `downsweep`: the prefix sums are pushed back down into the leaves.
requires 0 <= left && left < right && right < len(a)
requires -1 <= left - (right - left)
requires is_power_of_2(right - left)
requires a[right] == sum_range(a0, 0, left - (right - left) + 1)
requires is_disjoint(a0, a)
// Why3 also gets the two children's values from `phase1` (`a[left] = sum a0 (left-(right-left)+1) (left+1)` of the Node
// case). odin-prover cannot state that inductive, so the port leaves it out; the proof below runs out of hypotheses there.
decreases right - left
ensures partial_sum(a0, a, left, right)
ensures forall i in right + 1..<len(a) :: a[i] == old(a[i])
*/
downsweep :: proc(a0, a: []int, left, right: int) {
	tmp := a[right]
	a[right] = a[right] + a[left]
	a[left] = tmp
	if right > left + 1 {
		space := right - left
		downsweep(a0, a, left - space / 2, left)
		downsweep(a0, a, right - space / 2, right)
	}
}

/* @Verif
// Why3's `compute_sums`: after the two walks, a[i] is the sum of a0[0 .. i].
requires len(a) >= 2
requires is_power_of_2(len(a))
ensures forall i in 0..<len(a) :: a[i] == sum_range(old(a), 0, i)
*/
compute_sums :: proc(a: []int) {
	a0 := make([]int, len(a))
	defer delete(a0)
	copy(a0, a)
	l := len(a)
	left := l / 2 - 1
	right := l - 1
	upsweep(a, left, right)
	a[right] = 0
	downsweep(a0, a, left, right)
}
