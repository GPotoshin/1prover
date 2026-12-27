package pigeonhole

import "core:fmt"

// odin run test/toccata/pigeonhole
main :: proc() {
	// Five values in four places: two of them must be the same.
	f := []int{0, 3, 2, 3, 1}
	i1, i2 := pigeonhole(len(f), 4, f)
	assert(0 <= i1 && i1 < i2 && i2 < len(f) && f[i1] == f[i2])

	// More values than places, always.
	for n in 2..=200 {
		m := n / 2
		values := make([]int, n)
		defer delete(values)
		for i in 0..<n do values[i] = i * 37 % m
		a, b := pigeonhole(n, m, values)
		assert(0 <= a && a < b && b < n && values[a] == values[b])
	}
	p, q := pigeonhole(3, 2, []int{1, 0, 1})
	fmt.println(i1, i2, p, q)
	assert(p == 0 && q == 2)
}
