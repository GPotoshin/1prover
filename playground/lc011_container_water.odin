package lc011

/* @Verif
area :: pred(h: []int, i: int, j: int) -> Zahl {
	Zahl(j - i) * Zahl(h[i] if h[i] <= h[j] else h[j])
}
*/

/* @Verif
requires forall k in 0..<len(height) :: 0 <= height[k] && height[k] <= 1_000_000_000
ensures result >= 0
ensures forall i in 0..<len(height), j in (i+1)..<len(height) :: area(height, i, j) <= Zahl(result)
ensures len(height) < 2 || exists i in 0..<len(height), j in (i+1)..<len(height) :: area(height, i, j) == Zahl(result)
*/
max_area :: proc(height: []int) -> int {
	if len(height) < 2 {
		return 0
	}
	l := 0
	r := len(height) - 1
	best := 0
	for l < r {
		w := r - l
		h := height[l] if height[l] < height[r] else height[r]
		cur := w * h
		if cur > best {
			best = cur
		}
		if height[l] < height[r] {
			l += 1
		} else {
			r -= 1
		}
	}
	return best
}
