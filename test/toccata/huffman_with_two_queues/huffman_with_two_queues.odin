package huffman_with_two_queues

// Huffman with two queues (Why3 gallery, examples/huffman_with_two_queues.mlw). The input is a sorted sequence of
// weights; the sums of pairs go into a second sequence y that stays sorted, so the two smallest weights are always
// among x[0], x[1], y[0], y[1]. The result is the sum of all the weights, which is what the merged tree adds up.
//
// The input is the first queue. Each merge appends to the second queue,
// so its tail also counts how many merges have taken place.

/* @Verif
sum_range :: func(a: []int, from, to: Zahl) -> Zahl { 0 if to <= from else a[to - 1] + sum_range(a, from, to - 1) }

sorted_range :: pred(a: []int, from, to: Zahl) -> bool { forall i in from..<to, j in i..<to :: a[i] <= a[j] }

queue :: pred(a: []int, start, end, lower: Zahl) -> bool {
	0 <= start && start <= end && end <= len(a) && sorted_range(a, start, end) &&
	(forall i in start..<end :: lower <= a[i])
}

pop_sum :: lemma(a: []int, start, end: Zahl) {
	requires 0 <= start && start < end && end <= len(a)
	decreases end - start
	ensures sum_range(a, start, end) == a[start] + sum_range(a, start+1, end)
}

nonnegative :: lemma(a: []int, start, end: Zahl) {
	requires queue(a, start, end, 0)
	decreases end - start
	ensures sum_range(a, start, end) >= 0
}

same_sum :: lemma(a, b: []int, start, end: Zahl) {
	requires 0 <= start && start <= end && end <= len(a) && end <= len(b)
	requires forall i in start..<end :: a[i] == b[i]
	decreases end - start
	ensures sum_range(a, start, end) == sum_range(b, start, end)
}
*/

/* @Verif
requires queue(x, i, len(x), 0) && queue(y, j, tail, 0)
requires i < len(x) || j < tail
ensures queue(x, p, len(x), v) && queue(y, q, tail, v)
ensures i <= p && j <= q && (p-i) + (q-j) == 1
ensures 0 <= v && (i < len(x) && v == x[i] || j < tail && v == y[j])
ensures sum_range(x, i, len(x)) + sum_range(y, j, tail) == Zahl(v) + sum_range(x, p, len(x)) + sum_range(y, q, tail)
*/
pop :: proc(x, y: []int, i, j, tail: int) -> (v, p, q: int) {
	if j == tail || i < len(x) && x[i] <= y[j] {
		// @Verif use pop_sum(x, i, len(x))
		return x[i], i+1, j
	}
	// @Verif use pop_sum(y, j, tail)
	return y[j], i, j+1
}
/* @Verif
requires len(s) > 0 && is_sorted(s)
// Why3's ints are unbounded, Odin's are not: the weights are counts, so none is negative and they fit when added up.
requires forall i in 0..<len(s) :: s[i] >= 0
requires sum_range(s, 0, len(s)) <= max(int)
ensures result == sum_range(s, 0, len(s))
*/
huffman_coding :: proc(s: []int) -> int {
	y := make([]int, len(s))
	defer delete(y)
	i, j := 0, 0
	/* @Verif
	invariant queue(s, i, len(s), 0) && queue(y, j, tail, 0)
	invariant Zahl(i) + j == 2 * Zahl(tail)
	invariant sum_range(s, i, len(s)) + sum_range(y, j, tail) == sum_range(s, 0, len(s))
	invariant tail > j ==> forall k in i..<len(s) :: y[tail-1] <= 2 * Zahl(s[k])
	invariant tail > j ==> forall k in j..<tail :: y[tail-1] <= 2 * Zahl(y[k])
	*/
	for tail in 0..<len(s)-1 {
		a, p, q := pop(s, y, i, j, tail)
		b, u, v := pop(s, y, p, q, tail)
		// @Verif assert a <= b
		// @Verif use nonnegative(s, u, len(s))
		// @Verif use nonnegative(y, v, tail)
		// @Verif assert Zahl(a)+b <= max(int)
		// @Verif label Before
		y[tail] = a + b
		// @Verif use same_sum(at(y, Before), y, v, tail)
		i, j = u, v
	}
	if i < len(s) do return s[i]
	return y[j]
}
