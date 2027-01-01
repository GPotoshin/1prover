package verifythis_2024_challenge0

import "core:strings"

/*
VerifyThis 2024, challenge 0: ropes with deletion and insertion. From the Toccata gallery (Why3).

https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2024_challenge0.en.html

A rope is a binary tree of strings. `Leaf s` stands for the string s, and `Node wl rl rr` for the concatenation of rl
and rr, with wl the length of rl written down in the node. `valid` says the weights are right, `str_len` reads a length
through the tree, `concat` puts two ropes together, `split` cuts one at an index, `delete` and `insert` cut and glue.

Why3 has `type str = seq char` with `++`, `[.. i]` and `[i ..]`. Odin has strings and slices of bytes, but a slice
cannot be a field of a struct here ("a type that can't be in a struct"), while a `string` can, so a leaf holds a
`string` and a node holds no text of its own — the same modelling the `ropes` port in this directory uses.
*/

// A rope. A leaf has `text` and no children; a node has children, empty text, and `weight` = the length of its left one.
Rope :: struct {
	text:   string,
	weight: int,
	left:   ^Rope,
	right:  ^Rope,
}

/* @Verif
// How many characters the rope stands for: Why3's `length (to_str r)`.
rope_len :: func(r: ^Rope) -> Nat {
	0 if r == nil else (len(r.text) if r.left == nil && r.right == nil else rope_len(r.left) + rope_len(r.right))
}

// An empty leaf adds no bytes, but a descent still removes a node.
nodes :: func(r: ^Rope) -> Nat { 0 if r == nil else 1 + nodes(r.left) + nodes(r.right) }

is_leaf :: pred(r: ^Rope) -> bool { r != nil && r.left == nil && r.right == nil }

// Why3's `valid`: every node's weight is the length of what its left child stands for. Why3's rope is a sum type with an
// explicit empty, Odin's is a pointer whose nil is that empty rope, so a node may have a missing child.
valid :: pred(r: ^Rope) -> bool {
	r == nil || (is_leaf(r) || (r.weight == rope_len(r.left) && valid(r.left) && valid(r.right)))
}
*/

/* @Verif
requires valid(r)
requires rope_len(r) <= max(int)
ensures result == rope_len(r)
*/
str_len :: proc(r: ^Rope) -> int {
	if r == nil {
		return 0
	}
	if r.left == nil && r.right == nil {
		return len(r.text)
	}
	return r.weight + str_len(r.right)
}

/* @Verif
requires valid(left) && valid(right)
// Only the left weight is stored in a machine integer.
requires rope_len(left) <= max(int)
ensures valid(result)
ensures rope_len(result) == rope_len(left) + rope_len(right)
*/
concat :: proc(left, right: ^Rope) -> ^Rope {
	return new_clone(Rope{text = "", weight = str_len(left), left = left, right = right})
}

/* @Verif
// Why3's `split`: the rope is cut at i, and the two pieces stand for the two halves of its string.
requires valid(rope)
requires 0 <= i && i <= rope_len(rope)
requires rope_len(rope) <= max(int)
decreases nodes(rope)
ensures valid(left) && valid(right)
ensures rope_len(left) == i
ensures rope_len(right) == rope_len(rope) - i
*/
split :: proc(rope: ^Rope, i: int) -> (left: ^Rope, right: ^Rope) {
	if rope == nil {
		return nil, nil
	}
	if rope.left == nil && rope.right == nil {
		return new_clone(Rope{text = rope.text[0:i], weight = 0, left = nil, right = nil}),
			new_clone(Rope{text = rope.text[i:], weight = 0, left = nil, right = nil})
	}
	if i < rope.weight {
		a, b := split(rope.left, i)
		return a, concat(b, rope.right)
	} else if i > rope.weight {
		a, b := split(rope.right, i - rope.weight)
		return concat(rope.left, a), b
	}
	return rope.left, rope.right
}

/* @Verif
requires valid(r)
requires 0 <= i && i <= rope_len(r)
requires 0 <= size && size <= rope_len(r) - i
requires rope_len(r) <= max(int)
ensures valid(result)
ensures rope_len(result) == rope_len(r) - size
*/
delete :: proc(r: ^Rope, i, size: int) -> ^Rope {
	left, remaining := split(r, i)
	_, right := split(remaining, size)
	return concat(left, right)
}

// Why3's `val predicate is_short (r: str)`: abstract in the source. A leaf is short when it is below this length, which
// is the only thing concat2 needs of it.
SHORT :: 8

/* @Verif
requires valid(left) && valid(right)
requires rope_len(left) + rope_len(right) <= max(int)
ensures valid(result)
ensures rope_len(result) == rope_len(left) + rope_len(right)
*/
concat2 :: proc(left, right: ^Rope) -> ^Rope {
	if right != nil && right.left == nil && right.right == nil && len(right.text) < SHORT {
		if left != nil && left.left == nil && left.right == nil && len(left.text) < SHORT {
			return new_clone(Rope{text = strings.concatenate({left.text, right.text}), weight = 0, left = nil, right = nil})
		}
		if left != nil &&
		   left.left != nil &&
		   left.right != nil &&
		   left.right.left == nil &&
		   left.right.right == nil &&
		   len(left.right.text) < SHORT {
			joined := strings.concatenate({left.right.text, right.text})
			return new_clone(
				Rope{
					text = "",
					weight = left.weight,
					left = left.left,
					right = new_clone(Rope{text = joined, weight = 0, left = nil, right = nil}),
				},
			)
		}
	}
	return concat(left, right)
}

/* @Verif
requires valid(r)
requires 0 <= i && i <= rope_len(r)
requires rope_len(r) <= max(int)
requires len(to_insert) <= max(int)
ensures valid(result)
ensures rope_len(result) == rope_len(r) + len(to_insert)
*/
insert :: proc(r: ^Rope, i: int, to_insert: string) -> ^Rope {
	left, right := split(r, i)
	return concat(left, concat(new_clone(Rope{text = to_insert, weight = 0, left = nil, right = nil}), right))
}

/* @Verif
// Why3's test_delete: "lizard" without "iz" is "lard".
requires valid(r) && rope_len(r) >= 4
requires rope_len(r) <= max(int)
ensures rope_len(result) == rope_len(r) - 2
*/
test_delete :: proc(r: ^Rope) -> ^Rope {
	return delete(r, 1, 2)
}

/* @Verif
// Why3's test_insert: "lard" with "iz" at 1 is "lizard".
requires valid(r) && rope_len(r) >= 4
requires rope_len(r) <= max(int)
ensures rope_len(result) == rope_len(r) + 2
*/
test_insert :: proc(r: ^Rope) -> ^Rope {
	return insert(r, 1, "iz")
}
