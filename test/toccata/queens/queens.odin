package queens

/*
How many ways are there to put a queen into every row of a board such that none attacks another one? This is the program

	t(a,b,c){int d=0,e=a&~b&~c,f=1;if(a)for(f=0;d=(e-=d)&-e;f+=t(a-d,(b+d)*2,(c+d)/2));return f;}

with sets instead of numbers, as in the first part of the original.
*/

Columns :: bit_set[0..<32; u32]

/* @Verif
// Nothing in the rows before k attacks column c of row k.
is_free :: pred(at: []int, k, c: Zahl) -> bool { forall j in 0..<k :: at[j] != c && at[j] + (k - j) != c && at[j] - (k - j) != c }

// In so many ways the rows from k on can be filled, if the queen of row k is before column c.
ways :: pred(at: []int, k, c: Zahl) -> Nat {
	decreases len(at) - k, c
	1 if k >= len(at) else 0 if c <= 0 else ways(at, k, c - 1) + (ways(with_element(at, k, c - 1), k + 1, len(at)) if is_free(at, k, c - 1) else 0)
}

only_the_rows_before :: lemma(a, b: []int, k, c: Zahl) {
	requires len(a) == len(b) && 0 <= k && c <= len(a) && forall j in 0..<k :: a[j] == b[j]
	ensures ways(a, k, c) == ways(b, k, c)
	decreases len(a) - k, c
}
*/

// @Verif ensures forall c in 0..<32 :: c in result == (c - 1 in s)
one_further :: proc(s: Columns) -> Columns { return transmute(Columns)(transmute(u32)s << 1) }

// @Verif ensures forall c in 0..<32 :: c in result == (c + 1 in s)
one_back :: proc(s: Columns) -> Columns { return transmute(Columns)(transmute(u32)s >> 1) }

// 'at' has the columns of the first k queens, 'free' the columns without one, and 'left' and 'right' what they attack in row k along the diagonals.
/* @Verif
requires len(at) <= 32 && 0 <= k && k <= len(at) && ways(at, k, len(at)) <= max(int) && forall j in 0..<k :: 0 <= at[j] && at[j] < len(at)
requires forall c in 0..<32 :: c in free == (c < len(at) && forall j in 0..<k :: at[j] != c)
requires forall c in 0..<32 :: c in left == (exists j in 0..<k :: at[j] + (k - j) == c)
requires forall c in 0..<32 :: c in right == (exists j in 0..<k :: at[j] - (k - j) == c)
ensures result == old(ways(at, k, len(at))) && forall j in 0..<k :: at[j] == old(at)[j]
*/
fill :: proc(at: []int, k: int, free, left, right: Columns) -> (result: int) {
	if k == len(at) do return 1
	// @Verif invariant result == old(ways(at, k, min(c, len(at)))) && forall j in 0..<k :: at[j] == old(at)[j]
	for c in free - left - right {
		at[k] = c
		// @Verif use only_the_rows_before(with_element(old(at), k, c), at, k + 1, len(at))
		// @Verif assert is_free(old(at), k, c) && ways(old(at), k, c + 1) <= max(int)
		result += fill(at, k + 1, free - {c}, one_further(left + {c}), one_back(right + {c}))
	}
	return
}

// @Verif requires len(at) <= 32 && ways(at, 0, len(at)) <= max(int)
// @Verif ensures result == old(ways(at, 0, len(at)))
queens :: proc(at: []int) -> int {
	all: Columns
	// @Verif invariant forall c in 0..<32 :: c in all == (c < i)
	for i in 0..<len(at) do all += {i}
	return fill(at, 0, all, {}, {})
}
