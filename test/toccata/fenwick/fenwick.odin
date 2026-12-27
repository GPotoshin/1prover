package fenwick

// The sums of all ranges of a list whose numbers can change. The numbers are the last ones in 'tree', and everything before them is the sum
// of its two children: tree[i] == tree[2 * i + 1] + tree[2 * i + 2].

/* @Verif
count :: pred(tree: []int) -> int { (len(tree) + 1) / 2 }
is_tree :: pred(tree: []int) -> bool {
	(len(tree) == 0 || len(tree) % 2 == 1) &&
	forall i in 0..<count(tree) - 1 :: tree[i] == Zahl(tree[2 * i + 1]) + tree[2 * i + 2]
}
sum :: pred(a: []int, from, to: Zahl) -> Zahl { 0 if to <= from else sum(a, from, to - 1) + a[to - 1] }

// The children of from..<to are 2 * from + 1..<2 * to + 1.
of_children :: lemma(tree: []int, from, to: Zahl) {
	requires is_tree(tree) && 0 <= from && from <= to && 2 * to < len(tree)
	ensures sum(tree, 2 * from + 1, 2 * to + 1) == sum(tree, from, to)
}
without_first :: lemma(a: []int, from, to: Zahl) { requires 0 <= from && from < to && to <= len(a) ensures sum(a, from, to) == a[from] + sum(a, from + 1, to) }

has_small_numbers :: pred(a: []int) -> bool { len(a) <= 1 << 20 && forall x in a :: abs(Zahl(x)) <= 1 << 40 }
is_small :: lemma(a: []int, from, to: Zahl) {
	requires has_small_numbers(a) && 0 <= from && from <= to && to <= len(a)
	ensures abs(sum(a, from, to)) <= (to - from) * (1 << 40)
}
*/

// @Verif requires 0 <= n && n <= 1 << 40
// @Verif ensures is_tree(result) && len(result) == max(2 * n - 1, 0) && forall x in result :: x == 0
create :: proc(n: int) -> []int { return make([]int, max(2 * n - 1, 0)) }

// @Verif requires is_tree(tree) && 0 <= at && at < count(tree)
// @Verif requires forall n in tree :: min(int) <= Zahl(n) + x && Zahl(n) + x <= max(int)
// @Verif ensures is_tree(tree) && forall i in count(tree) - 1..<len(tree) :: tree[i] == old(tree[i]) + (x if i == count(tree) - 1 + at else 0)
add :: proc(tree: []int, at, x: int) {
	i := len(tree) / 2 + at
	tree[i] += x
	// @Verif invariant 0 <= i && forall k in 0..<i :: tree[k] == old(tree[k])
	// @Verif invariant forall k in 0..<count(tree) - 1 :: tree[k] == Zahl(tree[2 * k + 1]) + tree[2 * k + 2] - (x if i == 2 * k + 1 || i == 2 * k + 2 else 0)
	for i != 0 {
		i = (i - 1) / 2
		tree[i] += x
	}
}

// @Verif requires is_tree(tree) && has_small_numbers(tree) && 0 <= from && from <= to && to <= count(tree)
// @Verif ensures result == sum(tree, len(tree) / 2 + from, len(tree) / 2 + to)
query :: proc(tree: []int, from, to: int) -> (result: int) {
	low, high := len(tree) / 2 + from, len(tree) / 2 + to
	// @Verif use is_small(tree, low, high)
	// @Verif invariant 0 <= low && low <= high && high <= len(tree) && result + sum(tree, low, high) == sum(tree, len(tree) / 2 + from, len(tree) / 2 + to)
	for low != high {
		// @Verif use without_first(tree, low, high)
		// @Verif use of_children(tree, low / 2, (high - 1) / 2)
		if low % 2 == 0 do result += tree[low]
		low /= 2
		high -= 1
		if high % 2 == 1 do result += tree[high]
		high /= 2
		// @Verif use is_small(tree, low, high)
	}
	return
}
