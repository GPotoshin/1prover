package lc003_inv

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
	/* @Verif
	invariant 0 <= start && start <= i && i <= len(s)
	invariant 0 <= best && best <= i
	invariant forall k in 0..<i :: s[k] in last && last[s[k]] >= k && last[s[k]] < i && s[last[s[k]]] == s[k]
	invariant forall x: int :: x in last ==> 0 <= last[x] && last[x] < i && s[last[x]] == x
	invariant all_distinct(s, start, i)
	invariant forall l in 0..<start :: !all_distinct(s, l, i)
	invariant start == 0 || exists k in start..<i :: s[k] == s[start - 1]
	invariant forall l in 0..=i, r in l..=i :: all_distinct(s, l, r) ==> r - l <= best
	invariant exists l in 0..=i, r in l..=i :: all_distinct(s, l, r) && r - l == best
	*/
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
