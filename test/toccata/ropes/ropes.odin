package ropes

// Ropes (Boehm, Atkinson and Plass, "Ropes: an Alternative to Strings"), ported from the Why3 gallery example of the same
// name. A rope is a binary tree of strings: a leaf is a substring of a string, an application is the concatenation of its
// two children. `count` is the length Why3 stores in every node, so it is the number of characters the node stands for.

Rope :: struct {
	text:  string, // the leaf's string, empty for an application
	ofs:   int,    // where the leaf starts in it
	count: int,    // how many characters the node stands for
	left:  ^Rope,
	right: ^Rope,
}

MAX :: 41 // queue size parameter, with room for ropes shorter than fib(MAX + 1)

// The Fibonacci numbers of the original's int.Fibonacci, which the code needs as numbers and the clauses as `fib`.
// @Verif requires 0 <= n && fib(Zahl(n) + 1) <= max(int)
// @Verif ensures result == fib(n)
fibonacci :: proc(n: int) -> int {
	a, b := 0, 1
	// @Verif invariant a == fib(i) && b == fib(i + 1)
	for i := 0; i < n; i += 1 {
		// @Verif use grows(i + 2, Zahl(n) + 1)
		a, b = b, a + b
	}
	return a
}

/* @Verif
rope_len :: func(r: ^Rope) -> Nat { 0 if r == nil else r.count }
is_leaf :: pred(r: ^Rope) -> bool { r != nil && r.left == nil && r.right == nil }
is_app :: pred(r: ^Rope) -> bool { r != nil && r.left != nil && r.right != nil }
count_nodes :: func(r: ^Rope) -> Nat { 0 if r == nil else 1 + count_nodes(r.left) + count_nodes(r.right) }
q_len :: func(q: []^Rope, lo, hi: Zahl) -> Zahl {
	decreases hi - lo
	0 if hi <= lo else rope_len(q[lo]) + q_len(q, lo + 1, hi)
}
fib :: func(n: Zahl) -> Nat { 0 if n <= 0 else (1 if n == 1 else fib(n - 1) + fib(n - 2)) }

grows :: lemma(k, n: Zahl) { requires k <= n ensures fib(k) <= fib(n) }

queue_ok :: pred(q: []^Rope) -> bool { forall j in 2..<len(q) :: 0 <= rope_len(q[j]) }

nonnegative :: lemma(q: []^Rope, i: Zahl) {
	requires queue_ok(q) && 2 <= i && i <= len(q)
	ensures 0 <= q_len(q, i, len(q))
	decreases len(q) - i
}

suffix :: lemma(q: []^Rope, i, j: Zahl) {
	requires queue_ok(q) && 2 <= i && i <= j && j <= len(q)
	ensures q_len(q, j, len(q)) <= q_len(q, i, len(q))
	decreases j - i
}

empty_queue :: lemma(q: []^Rope, i: Zahl) {
	requires 2 <= i && i <= len(q) && forall j in i..<len(q) :: q[j] == nil
	ensures q_len(q, i, len(q)) == 0
	decreases len(q) - i
}

// the invariant of the original: a leaf holds a non-empty substring of its string, an application is two non-empty ropes
incount :: pred(r: ^Rope) -> bool {
	r == nil || (r.count > 0 && (is_leaf(r) || is_app(r)) &&
		(is_leaf(r) ==> (r.count > 0 && 0 <= r.ofs && r.count <= len(r.text) - r.ofs)) &&
		(is_app(r) ==> (incount(r.left) && incount(r.right) && r.count == rope_len(r.left) + rope_len(r.right))))
}
*/

/* @Verif
ensures rope_len(result) == 0
*/
empty_rope :: proc() -> ^Rope {
	return nil
}

/* @Verif
ensures result == (r == nil)
*/
is_empty :: proc(r: ^Rope) -> bool {
	return r == nil
}

/* @Verif
requires 0 <= len(s)
ensures rope_len(result) == len(s)
*/
of_string :: proc(s: string) -> ^Rope {
	if len(s) == 0 do return nil
	return new_clone(Rope{s, 0, len(s), nil, nil})
}

/* @Verif
requires incount(r)
requires 0 <= i && i < rope_len(r)
decreases rope_len(r)
*/
get :: proc(r: ^Rope, i: int) -> u8 {
	if r.left == nil && r.right == nil do return r.text[r.ofs + i]
	n := r.left.count
	if i < n do return get(r.left, i)
	return get(r.right, i - n)
}

/* @Verif
requires 0 <= rope_len(r1) && 0 <= rope_len(r2)
requires rope_len(r1) + rope_len(r2) <= max(int)
ensures rope_len(result) == rope_len(r1) + rope_len(r2)
*/
concat :: proc(r1, r2: ^Rope) -> ^Rope {
	if r1 == nil do return r2
	if r2 == nil do return r1
	return new_clone(Rope{"", 0, r1.count + r2.count, r1, r2})
}

/* @Verif
requires incount(r)
requires 0 <= new_len && 0 <= ofs && new_len <= rope_len(r) - ofs
decreases rope_len(r)
ensures rope_len(result) == new_len
*/
sub :: proc(r: ^Rope, ofs, new_len: int) -> ^Rope {
	if r == nil do return nil
	if r.left == nil && r.right == nil {
		if new_len == 0 do return nil
		return new_clone(Rope{r.text, r.ofs + ofs, new_len, nil, nil})
	}
	left := r.left.count - ofs
	right := new_len - left
	if right <= 0 do return sub(r.left, ofs, new_len)
	if left <= 0 do return sub(r.right, -left, new_len)
	return concat(sub(r.left, ofs, left), sub(r.right, 0, right))
}

// The `Balance` module of the original: a queue of ropes indexed by Fibonacci numbers, where the rope at i has fewer than
// fib(i+1) characters, so no queue holds more than logarithmically many ropes and a leaf goes to the smallest free slot.

/* @Verif
requires 2 <= i && i < len(q) && len(q) <= MAX + 1
requires queue_ok(q) && 0 < rope_len(r)
requires q_len(q, i, len(q)) + rope_len(r) < fib(len(q))
ensures queue_ok(q)
decreases len(q) - i
ensures forall j in 2..<i :: q[j] == old(q)[j]
ensures q_len(q, i, len(q)) == q_len(old(q), i, len(q)) + rope_len(r)
*/
insert :: proc(q: []^Rope, i: int, r: ^Rope) {
	// @Verif use nonnegative(q, i + 1)
	// @Verif use grows(i + 2, MAX + 2)
	// @Verif use grows(len(q), MAX + 2)
	r2 := concat(q[i], r)
	if r2.count < fibonacci(i + 1) {
		q[i] = r2
	} else {
		q[i] = nil
		insert(q, i + 1, r2)
	}
}

/* @Verif
requires queue_ok(q)
requires incount(r) && 2 < len(q) && len(q) <= MAX + 1
requires q_len(q, 2, len(q)) + rope_len(r) < fib(len(q))
ensures queue_ok(q)
decreases count_nodes(r)
ensures q_len(q, 2, len(q)) == q_len(old(q), 2, len(q)) + rope_len(r)
*/
insert_leaves :: proc(q: []^Rope, r: ^Rope) {
	if r == nil do return
	if r.left == nil && r.right == nil {
		insert(q, 2, r)
		return
	}
	insert_leaves(q, r.left)
	insert_leaves(q, r.right)
}

// Read the queue back from the top: the same text, in fibres of Fibonacci length.
/* @Verif
requires incount(r) && rope_len(r) < fib(MAX + 1)
ensures rope_len(result) == rope_len(r)
*/
balance :: proc(r: ^Rope) -> ^Rope {
	q := make([]^Rope, MAX + 1)
	// @Verif use empty_queue(q, 2)
	insert_leaves(q, r)
	out: ^Rope
	/* @Verif
	invariant 1 <= i && i <= MAX && 0 <= rope_len(out)
	invariant rope_len(out) == q_len(q, i + 1, MAX + 1)
	*/
	for i := MAX; i >= 2; i -= 1 {
		// @Verif use suffix(q, 2, i)
		out = concat(out, q[i])
	}
	return out
}
