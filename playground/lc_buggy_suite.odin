package lc_buggy

// Bug 1: Classic binary search overflow (low + high) / 2
/* @Verif
requires is_sorted(arr)
ensures -1 <= res && res < len(arr)
ensures res != -1 ==> arr[res] == key
ensures res == -1 ==> forall k in 0..<len(arr) :: arr[k] != key
*/
buggy_bsearch_overflow :: proc(arr: []int, key: int) -> (res: int) {
	lo := 0
	hi := len(arr) - 1
	res = -1
	for lo <= hi && res == -1 {
		mid := (lo + hi) / 2
		if arr[mid] == key {
			res = mid
		} else if arr[mid] < key {
			lo = mid + 1
		} else {
			hi = mid - 1
		}
	}
	return
}

// Bug 2: Off-by-one in search_insert (hi = len(nums) - 1 instead of len(nums))
/* @Verif
requires is_sorted(nums)
ensures 0 <= result && result <= len(nums)
ensures forall k in 0..<result :: nums[k] < target
ensures forall k in result..<len(nums) :: nums[k] >= target
*/
buggy_search_insert :: proc(nums: []int, target: int) -> int {
	lo := 0
	hi := len(nums) - 1
	for lo < hi {
		mid := lo + (hi - lo) / 2
		if nums[mid] < target {
			lo = mid + 1
		} else {
			hi = mid
		}
	}
	return lo
}

// Bug 3: Naive mid * mid <= x overflow in my_sqrt
/* @Verif
requires x >= 0
ensures result >= 0
ensures Zahl(result) * Zahl(result) <= Zahl(x)
ensures Zahl(x) < (Zahl(result) + 1) * (Zahl(result) + 1)
*/
buggy_sqrt_overflow :: proc(x: int) -> int {
	if x < 2 {
		return x
	}
	lo := 1
	hi := x / 2
	ans := 1
	for lo <= hi {
		mid := lo + (hi - lo) / 2
		if mid * mid <= x {
			ans = mid
			lo = mid + 1
		} else {
			hi = mid - 1
		}
	}
	return ans
}

// Bug 4: Empty slice crash in max_profit
/* @Verif
requires forall k in 0..<len(prices) :: 0 <= prices[k] && prices[k] <= 1_000_000_000
ensures result >= 0
*/
buggy_max_profit_empty :: proc(prices: []int) -> int {
	min_price := prices[0]
	best := 0
	for i in 1..<len(prices) {
		if prices[i] < min_price {
			min_price = prices[i]
		} else if prices[i] - min_price > best {
			best = prices[i] - min_price
		}
	}
	return best
}

// Bug 5: Wrong update in sort_colors (increments mid on case 2!)
/* @Verif
requires forall k in 0..<len(nums) :: nums[k] == 0 || nums[k] == 1 || nums[k] == 2
ensures is_sorted(nums)
ensures is_permutation(nums, old(nums))
*/
buggy_sort_colors :: proc(nums: []int) {
	lo := 0
	mid := 0
	hi := len(nums) - 1
	/* @Verif
	invariant 0 <= lo && lo <= mid && mid <= hi + 1 && hi < len(nums)
	invariant forall k in 0..<lo :: nums[k] == 0
	invariant forall k in lo..<mid :: nums[k] == 1
	invariant forall k in (hi + 1)..<len(nums) :: nums[k] == 2
	invariant forall k in 0..<len(nums) :: nums[k] == 0 || nums[k] == 1 || nums[k] == 2
	invariant is_permutation(nums, old(nums))
	*/
	for mid <= hi {
		switch nums[mid] {
		case 0:
			nums[lo], nums[mid] = nums[mid], nums[lo]
			lo += 1
			mid += 1
		case 1:
			mid += 1
		case 2:
			nums[mid], nums[hi] = nums[hi], nums[mid]
			hi -= 1
			mid += 1
		}
	}
}

// Bug 6: Max subarray initialized to 0 (fails on all-negative arrays!)
/* @Verif
requires len(nums) > 0
requires len(nums) <= 100
requires forall k in 0..<len(nums) :: -1000 <= nums[k] && nums[k] <= 1000
ensures exists k in 0..<len(nums) :: nums[k] <= result
*/
buggy_max_subarray_neg :: proc(nums: []int) -> int {
	cur := 0
	best := 0
	for i in 0..<len(nums) {
		cur = cur + nums[i] if cur + nums[i] > nums[i] else nums[i]
		if cur > best {
			best = cur
		}
	}
	return best
}

// Bug 7: Wrong requires / weak spec — doesn't catch swapped return!
/* @Verif
requires len(nums) >= 2
ensures result[0] >= 0 && result[1] >= 0
*/
weak_spec_example :: proc(nums: []int) -> [2]int {
	return {0, 1}
}
