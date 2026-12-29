package binary_search

// Six ways to look for x in a sorted slice, and one in a table

/* @Verif
requires is_sorted(a)
ensures found ==> 0 <= at && at < len(a) && a[at] == x
ensures !found ==> forall i in 0..<len(a) :: a[i] != x
*/
search :: proc(a: []int, x: int) -> (at: int, found: bool) {
	low, high := 0, len(a) - 1
	for low <= high {
		middle := low + (high - low) / 2
		if a[middle] < x do low = middle + 1
		else if a[middle] > x do high = middle - 1
		else do return middle, true
	}
	return 0, false
}

// Any number between them is good enough for the middle.

// @Verif requires 0 <= low && low <= high
// @Verif ensures low <= result && result <= high
somewhere :: proc(low, high: int) -> int { return low + (high - low) / 3 }

/* @Verif
requires is_sorted(a)
ensures found ==> 0 <= at && at < len(a) && a[at] == x
ensures !found ==> forall i in 0..<len(a) :: a[i] != x
*/
search_anywhere :: proc(a: []int, x: int) -> (at: int, found: bool) {
	low, high := 0, len(a) - 1
	for low <= high {
		middle := somewhere(low, high)
		if a[middle] < x do low = middle + 1
		else if a[middle] > x do high = middle - 1
		else do return middle, true
	}
	return 0, false
}

// Without a branch in the loop. It's the last one if there are several.

/* @Verif
requires is_sorted(a)
ensures found ==> 0 <= at && at < len(a) && a[at] == x && forall i in at + 1..<len(a) :: a[i] > x
ensures !found ==> forall i in 0..<len(a) :: a[i] != x
*/
search_last :: proc(a: []int, x: int) -> (at: int, found: bool) {
	if len(a) == 0 do return 0, false
	size := len(a)
	// @Verif invariant forall i in at + size..<len(a) :: a[i] > x
	for size > 1 {
		half := size / 2
		at = at + half if a[at + half] <= x else at
		size -= half
	}
	return at, a[at] == x
}

// With numbers of 32 bits (low + high) / 2 would overflow.

/* @Verif
requires is_sorted(a) && len(a) <= int(max(i32))
ensures found ==> 0 <= at && int(at) < len(a) && a[at] == x
ensures !found ==> forall i in 0..<len(a) :: a[i] != x
*/
search_32 :: proc(a: []i32, x: i32) -> (at: i32, found: bool) {
	low, high := i32(0), i32(len(a)) - 1
	for low <= high {
		middle := low + (high - low) / 2
		if a[middle] < x do low = middle + 1
		else if a[middle] > x do high = middle - 1
		else do return middle, true
	}
	return 0, false
}

// The first true

/* @Verif
requires forall i in 0..<len(a), j in i..<len(a) :: a[i] ==> a[j]
ensures 0 <= result && result <= len(a)
ensures forall i in 0..<len(a) :: a[i] == (i >= result)
*/
first_true :: proc(a: []bool) -> int {
	low, high := 0, len(a)
	for low < high {
		middle := low + (high - low) / 2
		if a[middle] do high = middle
		else do low = middle + 1
	}
	return low
}

/* @Verif
ghost steps: Zahl
log2 :: pred(n: int) -> Nat { 0 if n <= 1 else 1 + log2(n / 2) }
log2_grows :: lemma(m, n: int) { requires m <= n ensures log2(m) <= log2(n) }
*/

/* @Verif
requires is_sorted(a)
ensures found ==> 0 <= at && at < len(a) && a[at] == x
ensures !found ==> forall i in 0..<len(a) :: a[i] != x
ensures steps <= old(steps) + 1 + log2(len(a))
*/
search_fast :: proc(a: []int, x: int) -> (at: int, found: bool) {
	low, high := 0, len(a)
	// @Verif invariant 0 <= low && low <= high && high <= len(a)
	// @Verif invariant forall i in 0..<low :: a[i] < x
	// @Verif invariant forall i in high..<len(a) :: a[i] > x
	// @Verif invariant steps + (1 + log2(high - low) if low < high else 0) <= old(steps) + 1 + log2(len(a))
	for low < high {
		// @Verif ghost steps += 1
		middle := low + (high - low) / 2
		// @Verif use log2_grows(high - middle - 1, (high - low) / 2)
		if a[middle] < x do low = middle + 1
		else if a[middle] > x do high = middle
		else do return middle, true
	}
	return 0, false
}

/* @Verif
requires len(cells) == rows * columns && 0 <= rows && 0 <= columns && rows < 1 << 30 && columns < 1 << 30
requires forall r in 0..<rows, c in 0..<columns, d in c..<columns :: cells[r * columns + c] <= cells[r * columns + d]
requires forall r in 0..<rows, s in r..<rows, c in 0..<columns :: cells[r * columns + c] <= cells[s * columns + c]
ensures found ==> 0 <= row && row < rows && 0 <= column && column < columns && cells[row * columns + column] == x
ensures !found ==> forall r in 0..<rows, c in 0..<columns :: cells[r * columns + c] != x
*/
search_table :: proc(cells: []int, rows, columns, x: int) -> (row, column: int, found: bool) {
	column = columns - 1
	// @Verif invariant forall r in 0..<rows, c in 0..<columns :: r < row || c > column ==> cells[r * columns + c] != x
	for row < rows && column >= 0 {
		y := cells[row * columns + column]
		if y == x do return row, column, true
		if y < x do row += 1
		else do column -= 1
	}
	return 0, 0, false
}
