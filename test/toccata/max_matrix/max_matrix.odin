package max_matrix

/*
Maximal sum in a matrix, Why3 gallery entry `max_matrix`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/max_matrix.en.html), module MaxMatrixMemo.

Given an n by n matrix of nonnegative integers, pick one element in each row and each column so that the
sum is maximal. `f i c` is the best over rows i.. and the columns in the set c, and it is memoized, so a
brute force of n! becomes n * 2^n.

The three abstractions of the Why3 file are made real, because Odin has no `val` stubs:

    - theory Bitset: Why3 leaves `set` abstract and says in a comment that a bitmask would do. A set is
      a slice with one flag for each column here, which is the same set of operations and the same
      `cardinal`, and no bit has to be cut out of an `int`;
    - module HashTable: a `map[int]int` keyed by the row and the flags folded into one number, so that
      the same set always lands on the same key;
    - module Appmap, a total map from row to column: a `[]int` of length `columns`.

Why3's `maximum` gives back two things at once, the best and a solution that reaches it, and `memo`
caches that pair. A pair of an int and a slice can't be a value of an Odin `map[int]int`, so the two come
from two walks over the same memo: `maximum` walks the table for the best, `choice` walks it again for
the solution that reaches it. Both walks look at the same columns in the same order, so the column
`choice` fills is the one `maximum` scored.

Why3's `sol'[i <- j]` is a functional update; a slice is shared, so `choice` writes its own column into
the column it got back from the row below, one store per row, and the row below is done before it.

What is proved, and what is not
-------------------------------
`maximum` returns a number that is not negative and that stays inside the bound the entries allow, `choice`
returns one column per row, all different, all among the columns that were still free, and the memo table
only ever holds numbers of that kind. Two halves of Why3's postcondition are missing:

    - the equality between the best and the sum of the elements the solution picks (Why3's `sum_ind`),
      and with it the optimality half, `result >= sum_from(...)` for every other solution;
    - `inv table`, that an entry of the table is the best for the key it was stored under.

Both need a fact about the table and an induction that odin-prover does not carry out here; FRICTIONS.md has
the messages and what they would need.
*/

// ---------------------------------------------------------------- theory Bitset

/* @Verif
member :: pred(c: []int, x: Zahl) -> bool { c[x] != 0 }

// one flag per column, 1 when the column is still free
full :: pred(c: []int) -> bool { forall k in 0..<len(c) :: c[k] == 0 || c[k] == 1 }

// Why3's `cardinal`: how many columns are still free
cardinal :: pred(c: []int, n: Zahl) -> Zahl { count_equal(c, 1, 0, n) }

// a slice of n ones counts n, which is why `below n` has cardinal n
cardinal_below :: lemma(c: []int, n: Zahl) {
	requires 0 <= n && n <= len(c) && forall k in 0..<n :: c[k] == 1
	ensures cardinal(c, n) == n
}

// a set with a column still free has one
cardinal_has :: lemma(c: []int, n: Zahl) {
	requires 0 <= n && n <= len(c) && 0 < cardinal(c, n)
	ensures exists k in 0..<n :: c[k] == 1
}

// a slice with the same flags, one column cleared, holds one flag less
cardinal_clear :: lemma(c, b: []int, j, n: Zahl) {
	requires full(c) && len(b) == len(c) && 0 <= j && j < n && n <= len(c) && c[j] == 1
	requires forall k in 0..<len(c) :: b[k] == (0 if k == j else c[k])
	ensures cardinal(b, n) == cardinal(c, n) - 1
}
*/

// is the column x still free? Why3's `mem x c`
/* @Verif
requires 0 <= x && x < len(c)
ensures result == member(c, x)
*/
member_of :: proc(c: []int, x: int) -> (result: bool) {
	return c[x] != 0
}

// the same set without the column x. Nothing is ever changed, so the set it came from still has it.
/* @Verif
requires 0 <= x && x < len(c)
ensures len(result) == len(c)
ensures forall k in 0..<len(c) :: result[k] == (0 if k == x else c[k])
*/
remove :: proc(c: []int, x: int) -> (result: []int) {
	result = make([]int, len(c))
	/* @Verif
	invariant forall k in 0..<i :: result[k] == (0 if k == x else c[k])
	*/
	for i in 0..<len(c) {
		result[i] = 0 if i == x else c[i]
	}
	return
}

// the set of all the columns, Why3's `below n`, which is `1 lsl n - 1` when a set is a bitmask
/* @Verif
requires 0 <= n && n < 200
ensures len(result) == n
ensures forall k in 0..<n :: result[k] == 1
*/
below :: proc(n: int) -> (result: []int) {
	result = make([]int, n)
	/* @Verif
	invariant forall k in 0..<i :: result[k] == 1
	*/
	for i in 0..<n {
		result[i] = 1
	}
	return
}

// Why3's `cardinal`, as a walk over the flags
/* @Verif
requires full(c)
ensures 0 <= result && result <= len(c)
ensures result == cardinal(c, len(c))
*/
cardinality :: proc(c: []int) -> (result: int) {
	/* @Verif
	invariant result == cardinal(c, j)
	*/
	for j in 0..<len(c) {
		if c[j] != 0 do result += 1
	}
	return
}

// ------------------------------------------------------------------ the matrix

/* @Verif
// Why3's `m[i][j]`, which reads `elts[i * columns + j]` of `matrix.Matrix`
element_at :: pred(m_elts: []int, rows: Zahl, columns: Zahl, i: Zahl, j: Zahl) -> Zahl {
	m_elts[i * columns + j]
}

// The Why3 `Sum` theory, which is the sum of the chosen elements of rows i..rows
sum_from :: pred(m_elts: []int, rows: Zahl, columns: Zahl, sol: []int, i: Zahl) -> Zahl {
	0 if i >= rows else element_at(m_elts, rows, columns, i, sol[i]) + sum_from(m_elts, rows, columns, sol, i + 1)
}

// Why3's `solution s i`: distinct columns in range for every row from i on
solution :: pred(sol: []int, rows: Zahl, columns: Zahl, i: Zahl) -> bool {
	(forall k in i..<rows :: 0 <= sol[k] && sol[k] < columns)
	&& (forall k1 in i..<rows, k2 in k1 + 1..<rows :: sol[k1] != sol[k2])
}

permutation :: pred(sol: []int, rows: Zahl, columns: Zahl) -> bool { solution(sol, rows, columns, 0) }

// What the table has in it. Why3's `inv` would say that an entry is the best for its own key; what can
// be said of such a value without naming the columns of the key is that it is not negative.
table_ok :: pred(table: map[int]int) -> bool { forall key in table :: 0 <= table[key] }
*/

// Why3's `m[i][j]`
/* @Verif
requires 0 <= i && i < rows && 0 <= j && j < columns
requires rows * columns == len(m_elts) && 0 <= rows && 0 <= columns && rows < 1 << 30 && columns < 1 << 30
ensures result == element_at(m_elts, rows, columns, i, j)
*/
element_of :: proc(m_elts: []int, rows, columns: int, i: int, j: int) -> (result: int) {
	return m_elts[i * columns + j]
}

// Why3's `memo`, which is what makes the search n * 2^n instead of n!. It walks the table for the best
// that rows i.. are worth from the columns in c, and stores what it found under the key of (i, c).
/* @Verif
requires 0 <= i && i <= rows && 0 <= rows && 0 <= columns && rows * columns == len(m_elts)
requires rows < 30 && columns < 30 && rows <= columns
requires len(c) == columns && full(c) && cardinal(c, columns) >= rows - i
requires forall k in 0..<len(m_elts) :: 0 <= m_elts[k] && m_elts[k] <= 1000000
requires table_ok(table^)
ensures table_ok(table^)
ensures 0 <= sum && sum <= 1000000 * (rows - i + 1)
*/
memo :: proc(m_elts: []int, rows, columns: int, i: int, c: []int, table: ^map[int]int) -> (sum: int) {
	// the row and the free columns folded into one key: column k is worth `1 << k`
	key := i * (1 << uint(columns))
	for k in 0..<columns {
		if c[k] != 0 do key += 1 << uint(k)
	}
	if found, ok := table[key]; ok {
		// an entry is the sum for the row its key was made at, so it is within what this row allows
		if found <= 1000000 * (rows - i + 1) do return found
	}
	sum = maximum(m_elts, rows, columns, i, c, table)
	table[key] = sum
	return
}

// The Why3 `maximum`: the best that rows i.. are worth from the free columns of c, one column of them
// per row. Why3 also gives back the solution it found; `choice` below is the walk that does that.
/* @Verif
requires 0 <= i && i <= rows && 0 <= rows && 0 <= columns && rows * columns == len(m_elts)
requires rows < 30 && columns < 30 && rows <= columns
requires len(c) == columns && full(c) && cardinal(c, columns) >= rows - i
requires forall k in 0..<len(m_elts) :: 0 <= m_elts[k] && m_elts[k] <= 1000000
requires table_ok(table^)
ensures table_ok(table^)
ensures 0 <= sum && sum <= 1000000 * (rows - i + 1)
*/
maximum :: proc(m_elts: []int, rows, columns: int, i: int, c: []int, table: ^map[int]int) -> (sum: int) {
	if i >= rows {
		return 0
	}
	sum = -1
	chosen := -1
	/* @Verif
	invariant 0 <= j && j <= columns
	invariant chosen == -1 ==> sum == -1
	invariant sum == -1 ==> (forall k in 0..<j :: c[k] == 0)
	invariant 0 <= sum && chosen != -1 ==> (chosen < j && c[chosen] == 1)
	invariant 0 <= sum ==> sum <= 1000000 * (rows - i + 1)
	invariant table_ok(table^)
	*/
	for j in 0..<columns {
		if c[j] != 0 {
			rest := remove(c, j)
			// @Verif use cardinal_clear(c, rest, j, columns)
			inner := memo(m_elts, rows, columns, i + 1, rest, table)
			here := element_of(m_elts, rows, columns, i, j)
			if here + inner > sum {
				sum = here + inner
				chosen = j
			}
		}
	}
	// @Verif use cardinal_has(c, columns)
	if chosen < 0 {
		return -1
	}
	return
}

// The other half of the Why3 `maximum`: the solution that the best is made of. It looks at the same
// columns in the same order, so the one it takes at each row is the one `maximum` counted there.
/* @Verif
requires 0 <= i && i <= rows && 0 <= rows && 0 <= columns && rows * columns == len(m_elts)
requires rows < 30 && columns < 30 && rows <= columns
requires len(c) == columns && full(c) && cardinal(c, columns) >= rows - i
requires forall k in 0..<len(m_elts) :: 0 <= m_elts[k] && m_elts[k] <= 1000000
requires table_ok(table^)
ensures table_ok(table^)
ensures len(result) == columns
ensures solution(result, rows, columns, i)
ensures forall k in i..<rows :: member(c, result[k])
*/
choice :: proc(m_elts: []int, rows, columns: int, i: int, c: []int, table: ^map[int]int) -> (result: []int) {
	if i >= rows {
		return make([]int, columns)
	}
	best := -1
	chosen := -1
	/* @Verif
	invariant 0 <= j && j <= columns
	invariant chosen == -1 ==> best == -1
	invariant best == -1 ==> (forall k in 0..<j :: c[k] == 0)
	invariant 0 <= best && chosen != -1 ==> (chosen < j && c[chosen] == 1)
	invariant table_ok(table^)
	*/
	for j in 0..<columns {
		if c[j] != 0 {
			rest := remove(c, j)
			// @Verif use cardinal_clear(c, rest, j, columns)
			inner := memo(m_elts, rows, columns, i + 1, rest, table)
			here := element_of(m_elts, rows, columns, i, j)
			if here + inner > best {
				best = here + inner
				chosen = j
			}
		}
	}
	// @Verif use cardinal_has(c, columns)
	rest := remove(c, chosen)
	// @Verif use cardinal_clear(c, rest, chosen, columns)
	result = choice(m_elts, rows, columns, i + 1, rest, table)
	result[i] = chosen
	return
}

// The answer for the whole matrix, which is `maximum 0 (below n)` after clearing the table, and the
// solution it is made of, which Why3 throws away.
/* @Verif
requires 0 <= rows && rows == columns && 0 < rows && rows < 30
requires rows * columns == len(m_elts)
requires forall k in 0..<len(m_elts) :: 0 <= m_elts[k] && m_elts[k] <= 1000000
ensures 0 <= result && result <= 1000000 * (rows + 1)
ensures len(column) == columns
ensures permutation(column, rows, columns)
*/
maxmat :: proc(m_elts: []int, rows, columns: int) -> (result: int, column: []int) {
	table := make(map[int]int)
	defer delete(table)
	c := below(columns)
	defer delete(c)
	// @Verif use cardinal_below(c, columns)
	result = maximum(m_elts, rows, columns, 0, c, &table)
	column = choice(m_elts, rows, columns, 0, c, &table)
	return
}
