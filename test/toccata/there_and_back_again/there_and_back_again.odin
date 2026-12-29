package there_and_back_again

// Two puzzles from Danvy and Goldberg's "There and back again" (Why3 gallery, examples/there_and_back_again.mlw).
//
// 1. Convolution. Given x = [x1..xn] and y = [y1..yn] with n not known in advance, build
//        [(x1, yn), (x2, yn-1), ..., (xn, y1)]
//    in n recursive calls and with no auxiliary list.
// 2. Palindrome. Given a list of length n, decide whether it reads the same both ways, in ceil(n/2) recursive calls and
//    with no auxiliary list.
//
// The original builds `list ('a, 'a)` with `combine x (reverse y0)`. odin-prover has no tuple, so a pair is a small struct.
// `pairs x z` below is `combine x (reverse z)`, written as the recursion that walks x and the *end* of z at the same time --
// `last` and `init` do the reversing without ever building the reversed list, which is the point of the puzzle.

List :: struct {
	value: int,
	next:  ^List,
}

Pair :: struct {
	a, b: int,
	next: ^Pair,
}

/* @Verif
length :: pred(l: ^List) -> Nat { 0 if l == nil else 1 + length(l.next) }
last :: pred(l: ^List) -> int { decreases l  l.value if l.next == nil else last(l.next) }
init :: pred(l: ^List) -> ^List { decreases l  nil if l == nil || l.next == nil else &List{l.value, init(l.next)} }
take :: pred(l: ^List, k: Nat) -> ^List { decreases k  nil if k <= 0 || l == nil else &List{l.value, take(l.next, k - 1)} }
drop :: pred(l: ^List, k: Nat) -> ^List { decreases k  l if k <= 0 else drop(l.next, k - 1) }
// `combine x (reverse z)`: the k-th pair is the k-th of x with the k-th from the end of z
pairs :: pred(x, z: ^List) -> ^Pair { decreases x  nil if x == nil else &Pair{x.value, last(z), pairs(x.next, init(z))} }

take_all :: lemma(y: ^List) { ensures take(y, length(y)) == y decreases y }

// Peeling off the last element of a nonempty prefix.
split_last :: lemma(y: ^List, k: Nat) {
	requires k < length(y)
	ensures drop(y, k) != nil
	ensures drop(y, k + 1) == drop(y, k).next
	ensures init(take(y, k + 1)) == take(y, k)
	ensures last(take(y, k + 1)) == drop(y, k).value
	decreases k
}
*/

// Convolution without an auxiliary list: the recursion on x carries y along and drops its last element on the way back.
// @Verif requires length(x) <= length(y)
// @Verif ensures result == pairs(x, take(y, length(x)))
// @Verif ensures ys == drop(y, length(x))
// @Verif decreases x
convolution_rec :: proc(x, y: ^List) -> (result: ^Pair, ys: ^List) {
	if x == nil {
		return nil, y
	}
	// @Verif use split_last(y, length(x.next))
	r, rest := convolution_rec(x.next, y)
	if rest == nil {
		// the original's `| _ -> absurd`: length x <= length y rules this out
		return nil, nil
	}
	return new_clone(Pair{x.value, rest.value, r}), rest.next
}

// @Verif requires length(x) == length(y)
// @Verif ensures result == pairs(x, y)
convolution :: proc(x, y: ^List) -> ^Pair {
	// @Verif use take_all(y)
	r, _ := convolution_rec(x, y)
	return r
}

/* @Verif
// `pal x n`: the first n elements of x read the same both ways
pal :: pred(x: []int, n: int) -> bool { forall i in 0..<n :: x[i] == x[n - 1 - i] }
*/

// The original's `palindrome_rec x y` walks x from the front and y from the front too, with x twice as long, so that pairs
// meet in the middle. With a slice the same walk is two indices, which is what `lo` and `hi` are: the part still to check.
// @Verif ensures result == pal(x, len(x))
palindrome :: proc(x: []int) -> bool {
	lo, hi := 0, len(x) - 1
	/* @Verif
	invariant 0 <= lo && lo <= hi + 1 && hi < len(x)
	invariant forall i in 0..<lo :: x[i] == x[len(x) - 1 - i]
	decreases hi - lo + 1
	*/
	for lo < hi {
		if x[lo] != x[hi] {
			return false
		}
		lo += 1
		hi -= 1
	}
	return true
}
