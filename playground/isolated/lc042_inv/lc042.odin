package lc042_inv

/* @Verif
prefix_max :: pred(h: []int, n: int) -> int {
	h[0] if n <= 1 else (h[n - 1] if h[n - 1] > prefix_max(h, n - 1) else prefix_max(h, n - 1))
}

suffix_max :: pred(h: []int, i: int) -> int {
	h[len(h) - 1] if i >= len(h) - 1 else (h[i] if h[i] > suffix_max(h, i + 1) else suffix_max(h, i + 1))
}

water_at :: pred(h: []int, i: int) -> Zahl {
	Zahl(prefix_max(h, i + 1) if prefix_max(h, i + 1) < suffix_max(h, i) else suffix_max(h, i)) - Zahl(h[i])
}

total_water :: pred(h: []int, n: int) -> Zahl {
	0 if n <= 0 else total_water(h, n - 1) + water_at(h, n - 1)
}
*/

/* @Verif
requires forall k in 0..<len(height) :: 0 <= height[k] && height[k] <= 1_000_000
requires len(height) <= 1_000_000
ensures Zahl(result) == total_water(height, len(height))
*/
trap :: proc(height: []int) -> int {
	if len(height) == 0 {
		return 0
	}
	l := 0
	r := len(height) - 1
	lmax := 0
	rmax := 0
	water := 0
	/* @Verif
	invariant 0 <= l && l <= r && r < len(height)
	invariant 0 <= lmax && lmax <= 1_000_000
	invariant 0 <= rmax && rmax <= 1_000_000
	invariant l == 0 ? lmax == 0 : lmax == prefix_max(height, l)
	invariant r == len(height) - 1 ? rmax == 0 : rmax == suffix_max(height, r + 1)
	invariant 0 <= water && Zahl(water) <= 1_000_000 * Zahl(l + (len(height) - 1 - r))
	invariant Zahl(water) == total_water(height, l) + (total_water(height, len(height)) - total_water(height, r + 1))
	decreases r - l
	*/
	for l < r {
		if height[l] < height[r] {
			if height[l] >= lmax {
				lmax = height[l]
			} else {
				water += lmax - height[l]
			}
			l += 1
		} else {
			if height[r] >= rmax {
				rmax = height[r]
			} else {
				water += rmax - height[r]
			}
			r -= 1
		}
	}
	return water
}
