package lc003

/* @Verif
all_distinct :: pred(s: []int, l: int, r: int) {
	forall i in l..<r, j in (i+1)..<r :: s[i] != s[j]
}
*/

/* @Verif
ensures 0 <= result && result <= len(s)
ensures forall l in 0..=len(s), r in l..=len(s) :: all_distinct(s, l, r) ==> r - l <= result
ensures exists l in 0..=len(s), r in l..=len(s) :: all_distinct(s, l, r) && r - l == result
*/
longest_unique_subarray :: proc(s: []int) -> int {
	last: map[int]int
	start := 0
	best := 0
	for i in 0..<len(s) {
		if prev, ok := last[s[i]]; ok && prev >= start {
			start = prev + 1
		}
		last[s[i]] = i
		if i - start + 1 > best {
			best = i - start + 1
		}
	}
	return best
}
