package test

/* @Verif
is_sorted :: pred(s)
  (forall i, j: Int :: 0 <= i && i <= j && j < len(s) ==> s[i] <= s[j])
*/

/* @Verif
requires is_sorted(arr)
ensures 0 <= res && res < len(arr) ==> arr[res] == key
ensures res == -1 ==> (forall k: Int :: 0 <= k && k < len(arr) ==> arr[k] != key)
*/
binary_search :: proc(arr: []int, key: int) -> (res: int) {
	low: int
	heigh := len(arr) - 1
	res = -1


	/* @Verif
	invariant 0 <= low && high < len(arr)
	invariant res == -1 ==> (forall k: Int :: (0 <= k && k < low) || (high < k && k < len(arr)) ==> arr[k] != key)
	invariant res != -1 ==> 0 <= res && res < len(arr) && arr[res] == key
	*/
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
}
