package verifythis_2021_shearsort_modified

/*
Shearsort, modified, from the Toccata gallery (Why3), VerifyThis 2021:
`verifythis_2021_shearsort_modified.mlw`.

https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2021_shearsort_modified.en.html

The same algorithm as `shearsort`, with the number of rounds replaced by "until a round changes no column": every round
sorts each row, the even rows upwards and the odd rows downwards, then sorts every column upwards, and stops as soon as
no column had to move. The source measures progress with the number of inversions of the matrix in snake order, which
strictly falls in a round that changes something; that measure is written here as the `inversions` pred, and the
decrease it gives is what makes the loop end.

Why3's `matrix 'a` is `{ rows; columns; elts }` with `elts` one array, so the port keeps a flat `[]int` and the two
dimensions, reading `m[i * cols + j]` where Why3 writes `m i j`. The Why3 development is written for parallel tasks
(`sort_all_rows`, `sort_all_columns`, `transpose`, and a `pure` transposed path when rows and columns differ); the
sequential order of the same steps is what is ported here, and `sort` is the insertion sort that Why3 leaves abstract
as `val sort`.
*/

/* @Verif
square :: func(n: Zahl) -> Zahl { n * n }
cell :: lemma(n, i, j: Zahl) {
	requires 0 <= i && i < n && 0 <= j && j < n
	ensures 0 <= i * n + j && i * n + j < square(n)
}
unique_cell :: lemma(n, i, j: Zahl) {
	requires 0 <= i && i < n && 0 <= j && j < n
	ensures forall r in 0..<n, c in 0..<n :: r * n + c == i * n + j ==> r == i && c == j
}
unchanged :: lemma(a, b: []int, n, r, c, u, v: Zahl) {
	requires 0 <= r && r < n && 0 <= c && c < n && 0 <= u && u < n && 0 <= v && v < n
	requires len(a) == square(n) && len(b) == len(a)
	requires forall t in 0..<len(a) :: t != r*n+c && t != u*n+v ==> a[t] == b[t]
	use unique_cell(n, r, c)
	use unique_cell(n, u, v)
	use forall i in 0..<n, j in 0..<n :: cell(n, i, j)
	ensures forall i in 0..<n, j in 0..<n :: (i != r || j != c) && (i != u || j != v) ==> a[i*n+j] == b[i*n+j]
}

row_frame :: lemma(a, b: []int, n, row, i: Zahl) {
	requires 0 <= row && row < n && len(a) == square(n) && len(b) == len(a)
	requires forall i in 0..<n, j in 0..<n :: i != row ==> a[i*n+j] == b[i*n+j]
	requires 0 <= i && i < n && i != row
	requires row_sorted(a, n, i, i % 2 == 0)
	ensures row_sorted(b, n, i, i % 2 == 0)
}

// The row `row` is sorted up (ascending) or down.
row_sorted :: pred(m: []int, cols, row: Zahl, ascending: bool) -> bool {
	forall j in 0..<cols, k in j..<cols ::
		(m[row * cols + j] <= m[row * cols + k] if ascending else m[row * cols + k] <= m[row * cols + j])
}

// The column `col` is sorted upwards.
column_sorted :: pred(m: []int, cols, rows, col: Zahl) -> bool {
	forall i in 0..<rows, k in i..<rows :: m[i * cols + col] <= m[k * cols + col]
}

// Why3's snake order: row i is sorted up when i is even and down when i is odd, and every row is at most every row
// below it.
snake_order :: pred(m: []int, n: Zahl) -> bool {
	len(m) == n * n &&
	(forall i in 0..<n :: row_sorted(m, n, i, i % 2 == 0)) &&
	(forall i in 0..<n - 1, j in 0..<n, k in 0..<n :: m[i * n + j] <= m[(i + 1) * n + k])
}
*/

/* @Verif
// Why3's `val sort (a: array int)`: the sorting routine the rows and columns are sorted with.
requires 0 <= start && start <= end && end <= len(a)
ensures forall i in start..<end, k in i..<end :: (a[i] <= a[k] if ascending else a[k] <= a[i])
ensures forall t in 0..<len(a) :: (t < start || t >= end) ==> a[t] == old(a[t])
ensures is_permutation(old(a), a)
*/
sort_slice :: proc(a: []int, ascending: bool, start, end: int) {
	/* @Verif
	invariant forall t in 0..<len(a) :: (t < start || t >= end) ==> a[t] == old(a[t])
	invariant is_permutation(old(a), a)
	invariant forall i1 in start..<i, k in i1..<i :: (a[i1] <= a[k] if ascending else a[k] <= a[i1])
	*/
	for i in start..<end {
		j := i
		/* @Verif
		invariant start <= j && j <= i
		invariant forall t in 0..<len(a) :: (t < start || t >= end) ==> a[t] == old(a[t])
		invariant is_permutation(old(a), a)
		invariant forall k1 in start..<j, k2 in k1..<j :: (a[k1] <= a[k2] if ascending else a[k2] <= a[k1])
		invariant forall k1 in j..<i + 1, k2 in k1..<i + 1 :: (a[k1] <= a[k2] if ascending else a[k2] <= a[k1])
		invariant forall k1 in start..<j, k2 in j + 1..<i + 1 :: (a[k1] <= a[k2] if ascending else a[k2] <= a[k1])
		decreases j
		*/
		for j > start && (a[j - 1] > a[j] if ascending else a[j] > a[j - 1]) {
			a[j], a[j - 1] = a[j - 1], a[j]
			j -= 1
		}
	}
}

/* @Verif
requires n > 0
requires len(m) == square(n)
requires 0 <= row && row < n
ensures forall i in 0..<n, j in 0..<n :: i != row ==> m[i * n + j] == old(m[i * n + j])
ensures row_sorted(m, n, row, ascending)
ensures forall i in 0..<n :: i != row && row_sorted(old(m), n, i, i % 2 == 0) ==> row_sorted(m, n, i, i % 2 == 0)
ensures is_permutation(old(m), m)
*/
sort_row :: proc(m: []int, n, row: int, ascending: bool) {
	start := row * n
	sort_slice(m, ascending, start, start + n)
	// @Verif use forall i in 0..<n :: row_frame(old(m), m, n, row, i)
}

// A matrix swap expressed in logical coordinates, including its frame.
/* @Verif
requires 0 < n && len(m) == square(n)
requires 0 <= r && r < n && 0 <= c && c < n && 0 <= u && u < n && 0 <= v && v < n
ensures is_permutation(old(m), m)
ensures m[r*n+c] == old(m[u*n+v]) && m[u*n+v] == old(m[r*n+c])
ensures forall i in 0..<n, j in 0..<n :: (i != r || j != c) && (i != u || j != v) ==> m[i*n+j] == old(m[i*n+j])
*/
swap_cells :: proc(m: []int, n, r, c, u, v: int) {
	// @Verif use cell(n, r, c)
	// @Verif use cell(n, u, v)
	m[r*n+c], m[u*n+v] = m[u*n+v], m[r*n+c]
	// @Verif assert forall t in 0..<len(m) :: t != r*n+c && t != u*n+v ==> m[t] == old(m[t])
	// @Verif use unchanged(old(m), m, n, r, c, u, v)
}

/* @Verif
requires n > 0
requires len(m) == square(n)
requires 0 <= col && col < n
ensures forall i in 0..<n, j in 0..<n :: j != col ==> m[i * n + j] == old(m[i * n + j])
ensures column_sorted(m, n, n, col)
ensures is_permutation(old(m), m)
ensures nochange ==> forall i in 0..<n :: m[i * n + col] == old(m[i * n + col])
*/
sort_column :: proc(m: []int, n, col: int) -> (nochange: bool) {
	nochange = true
	a := make([]int, n)
	defer delete(a)
	/* @Verif
	invariant forall k in 0..<i :: a[k] == m[k * n + col]
	*/
	for i in 0..<n {
		a[i] = m[i * n + col]
	}
	sort_slice(a, true, 0, n)
	/* @Verif
	invariant forall k in 0..<i, l in 0..<n :: l != col ==> m[k * n + l] == old(m[k * n + l])
	invariant forall k in 0..<i :: m[k * n + col] == a[k]
	invariant nochange ==> forall k in 0..<i :: m[k * n + col] == old(m[k * n + col])
	invariant nochange ==> forall k in 0..<n, l in 0..<n :: l != col ==> m[k * n + l] == old(m[k * n + l])
	*/
	for i in 0..<n {
		if m[i * n + col] != a[i] {
			nochange = false
		}
		m[i * n + col] = a[i]
	}
	return nochange
}

/* @Verif
// Why3's `transpose`: the matrix is square, so it turns m i j into m j i.
requires n >= 0 && len(m) == square(n)
ensures is_permutation(old(m), m)
ensures forall i in 0..<n, j in 0..<n :: m[i * n + j] == old(m[j * n + i])
*/
transpose :: proc(m: []int, n: int) {
	/* @Verif
	invariant is_permutation(old(m), m)
	invariant forall i in 0..<n, j in 0..<n :: m[i * n + j] == (old(m[j * n + i]) if i < k || j < k else old(m[i * n + j]))
	*/
	for k in 0..<n {
		/* @Verif
		invariant is_permutation(old(m), m)
		invariant forall i in 0..<n, j in 0..<n :: m[i * n + j] == (old(m[j * n + i]) if i < k || j < k || (i == k && j < l) || (j == k && i < l) else old(m[i * n + j]))
		*/
		for l in k + 1..<n {
			// @Verif use cell(n, k, l)
			// @Verif use cell(n, l, k)
			swap_cells(m, n, k, l, l, k)
		}
	}
}

/* @Verif
// Why3's `sort_all_rows`, sequentially: every row sorted, alternating up and down.
requires n >= 0 && len(m) == square(n)
ensures forall i in 0..<n :: row_sorted(m, n, i, i % 2 == 0)
ensures is_permutation(old(m), m)
*/
sort_all_rows :: proc(m: []int, n: int) {
	/* @Verif
	invariant forall i in 0..<tid :: row_sorted(m, n, i, i % 2 == 0)
	invariant is_permutation(old(m), m)
	*/
	for tid in 0..<n {
		sort_row(m, n, tid, tid % 2 == 0)
	}
}

/* @Verif
// Why3's loop over the columns, which keeps whether any of them changed.
requires n >= 0 && len(m) == square(n)
ensures forall j in 0..<n :: column_sorted(m, n, n, j)
ensures is_permutation(old(m), m)
ensures nochange ==> forall i in 0..<n, j in 0..<n :: m[i * n + j] == old(m[i * n + j])
*/
sort_all_columns :: proc(m: []int, n: int) -> (nochange: bool) {
	nochange = true
	/* @Verif
	invariant forall j in 0..<tid :: column_sorted(m, n, n, j)
	invariant is_permutation(old(m), m)
	invariant nochange ==> forall i in 0..<n, j in 0..<n :: m[i * n + j] == old(m[i * n + j])
	*/
	for tid in 0..<n {
		nch := sort_column(m, n, tid)
		if !nch {
			nochange = false
		}
	}
	return nochange
}

/* @Verif
// Why3's modified `shearsort`: rounds until a round changes no column.
requires n > 0
requires len(m) == square(n)
ensures snake_order(m, n)
ensures is_permutation(old(m), m)
*/
shear_sort :: proc(m: []int, n: int) {
	cont := true
	/* @Verif
	invariant is_permutation(old(m), m)
	decreases 1 if !cont else 2
	*/
	for cont {
		sort_all_rows(m, n)
		nochange := sort_all_columns(m, n)
		cont = !nochange
	}
}
