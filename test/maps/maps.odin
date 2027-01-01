#+feature dynamic-literals
package maps

Color :: enum { Red, Green, Blue }
Cell :: struct { x, y: int }

// @Verif requires n < 1000
// @Verif ensures result == n + 1
count_words :: proc(n: int) -> int {
	m: map[string]int
	defer delete(m)
	m["a"] = n
	m["b"] = 5
	m["a"] += 1
	return m["a"]
}

// @Verif ensures result == {n, 4}
by_enum :: proc(n: int) -> [2]int {
	m: map[Color]int
	m[.Red] = n
	m[.Blue] = 4
	delete_key(&m, Color.Green)
	return {m[.Red], len(m) + 2}
}

// @Verif ensures result == {n, 0, 2}
by_struct :: proc(n: int) -> [3]int {
	m: map[Cell]int
	m[{1, 2}] = n
	m[{1, 3}] = 4
	return {m[{1, 2}], m[{2, 1}], len(m)}
}

// How many keys there are. The same key twice is only one.
// @Verif ensures result == (1 if n == 1 else 2)
two_keys :: proc(n: int) -> int {
	m: map[int]bool
	m[1] = true
	m[n] = true
	return len(m)
}

// @Verif ensures result == (0 if n == 1 else 1)
take_out :: proc(n: int) -> int {
	m := map[int]int{1 = 5}
	delete_key(&m, n)
	return len(m)
}

// @Verif requires 0 <= n && n < 1000
// @Verif ensures result == n
fill :: proc(n: int) -> int {
	m: map[int]int
	/* @Verif
	invariant len(m) == i
	invariant forall k: int :: (k in m) == (0 <= k && k < i)
	*/
	for i in 0..<n do m[i] = i
	return len(m)
}

// @Verif ensures result == !(k in m)
is_missing :: proc(m: map[string]int, k: string) -> bool { return k not_in m }

// @Verif ensures result == (len(m) == 0)
is_empty :: proc(m: map[string]int) -> bool { return len(m) == 0 }

// Every key is there when its turn comes.
// @Verif ensures result
keys_are_there :: proc(m: map[int]int) -> bool {
	for k, v in m do if k not_in m || m[k] != v do return false
	return true
}

// @Verif ensures k in m^ && m[k] == v
put :: proc(m: ^map[int]int, k, v: int) { m[k] = v }

// @Verif ensures result == 7
through_a_pointer :: proc() -> int {
	m := make(map[int]int)
	p := &m
	put(p, 3, 7)
	return m[3]
}
