package muller

/* @Verif
// How many of the first n aren't 0
nonzero :: pred(a: []int, n: Zahl) -> Nat { 0 if n <= 0 else nonzero(a, n - 1) + (1 if a[n - 1] != 0 else 0) }
*/

// What isn't 0, in the same order
// @Verif ensures len(result) == nonzero(a, len(a)) && forall i in 0..<len(a) :: a[i] != 0 ==> result[nonzero(a, i)] == a[i]
compact :: proc(a: []int) -> []int {
	count := 0
	for x in a do if x != 0 do count += 1
	result := make([]int, count)
	count = 0
	for x in a do if x != 0 {
		result[count] = x
		count += 1
	}
	return result
}
