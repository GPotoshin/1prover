package test

/* @Verif
is_sorted :: pred(s: []int) {
	forall i in 0..<len(s), j in i..<len(s) :: s[i] <= s[j]
}
*/

/* @Verif
requires is_sorted(arr)
ensures -1 <= res && res < len(arr)
ensures res != -1 ==> arr[res] == key
ensures res == -1 ==> (forall k in 0..<len(arr) :: arr[k] != key)
*/
binary_search :: proc(arr: []int, key: int) -> (res: int) {
	low: int
	high := len(arr) - 1
	res = -1

	// @Verif decreases high - low + 1 if res == -1 else 0
	for low <= high && res == -1 {
		mid := low + (high - low) / 2
		if arr[mid] == key {
			res = mid
		} else if arr[mid] < key {
			low = mid + 1
		} else {
			high = mid - 1
		}
	}
	return
}
