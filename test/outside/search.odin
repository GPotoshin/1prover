package search

// The place of the key in the sorted arr, or -1.
binary_search :: proc(arr: []int, key: int) -> (res: int) {
	low := 0
	high := len(arr) - 1
	res = -1
	for low <= high && res == -1 {
		middle := low + (high - low) / 2
		if arr[middle] == key {
			res = middle
		} else if arr[middle] < key {
			low = middle + 1
		} else {
			high = middle - 1
		}
	}
	return res
}

biggest :: proc(a, b: int) -> int { return a if a > b else b }
