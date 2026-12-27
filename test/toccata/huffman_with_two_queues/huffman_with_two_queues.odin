package huffman_with_two_queues

// Huffman with two queues (Why3 gallery, examples/huffman_with_two_queues.mlw). The input is a sorted sequence of
// weights; the sums of pairs go into a second sequence y that stays sorted, so the two smallest weights are always
// among x[0], x[1], y[0], y[1]. The result is the sum of all the weights, which is what the merged tree adds up.
//
// Why3 has immutable sequences and writes the queues as x <- x[2 ..] and y <- snoc y[2 ..] (y[0] + y[1]). Odin has no
// such suffixes, so each queue is a fixed buffer with a head index and a length: x[x_from ..< x_len] is what Why3 calls
// x. The buffer is long enough because a queue never holds more than all the weights together.

/* @Verif
sum_range :: pred(a: []int, from, to: Zahl) -> Zahl { 0 if to <= from else a[to - 1] + sum_range(a, from, to - 1) }

sorted_range :: pred(a: []int, from, to: Zahl) -> bool { forall i in from..<to, j in i..<to :: a[i] <= a[j] }
*/

/* @Verif
requires len(s) > 0 && is_sorted(s)
// Why3's ints are unbounded, Odin's are not: the weights are counts, so none is negative and they fit when added up.
requires forall i in 0..<len(s) :: s[i] >= 0
requires sum_range(s, 0, len(s)) <= max(int)
ensures result == sum_range(s, 0, len(s))
*/
huffman_coding :: proc(s: []int) -> int {
	x := make([]int, len(s))
	defer delete(x)
	y := make([]int, len(s))
	defer delete(y)
	for w, i in s do x[i] = w
	x_from, x_len, y_from, y_len := 0, len(s), 0, 0
	/* @Verif
	invariant 0 <= x_from && x_from <= x_len && x_len <= len(x)
	invariant 0 <= y_from && y_from <= y_len && y_len <= len(y)
	invariant x_len - x_from + y_len - y_from > 0
	invariant sum_range(x, x_from, x_len) + sum_range(y, y_from, y_len) == sum_range(s, 0, len(s))
	invariant sorted_range(x, x_from, x_len) && sorted_range(y, y_from, y_len)
	invariant x_len - x_from >= 2 && y_len - y_from >= 1 ==> y[y_len - 1] <= x[x_from] + x[x_from + 1]
	invariant x_len - x_from >= 1 && y_len - y_from >= 2 ==> y[y_len - 1] <= x[x_from] + y[y_from]
	invariant y_len - y_from >= 2 ==> y[y_len - 1] <= y[y_from] + y[y_from + 1]
	decreases x_len - x_from + y_len - y_from
	*/
	for (x_len - x_from) + (y_len - y_from) >= 2 {
		if y_len - y_from == 0 {
			// y <- snoc y (x[0] + x[1]); x <- x[2 ..]
			y[y_len] = x[x_from] + x[x_from + 1]
			y_len += 1
			x_from += 2
		} else if x_len - x_from == 0 {
			// y <- snoc y[2 ..] (y[0] + y[1])
			sum := y[y_from] + y[y_from + 1]
			y_from += 2
			y[y_len] = sum
			y_len += 1
		} else if x[x_from] <= y[y_from] {
			if x_len - x_from >= 2 && x[x_from + 1] <= y[y_from] {
				y[y_len] = x[x_from] + x[x_from + 1]
				y_len += 1
				x_from += 2
			} else {
				// y <- snoc y[1 ..] (x[0] + y[0]); x <- x[1 ..]
				y[y_len] = x[x_from] + y[y_from]
				y_len += 1
				x_from += 1
				y_from += 1
			}
		} else {
			if y_len - y_from >= 2 && y[y_from + 1] <= x[x_from] {
				sum := y[y_from] + y[y_from + 1]
				y_from += 2
				y[y_len] = sum
				y_len += 1
			} else {
				y[y_len] = x[x_from] + y[y_from]
				y_len += 1
				x_from += 1
				y_from += 1
			}
		}
	}
	if x_len - x_from > 0 do return x[x_from]
	return y[y_from]
}
