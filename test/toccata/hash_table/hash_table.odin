package hash_table

// Each bucket is a list, and the first entry with a key is the one that counts. What a table says is what find() returns.
Entry :: struct { key, value: int, next: ^Entry }

// @Verif requires n > 0
// @Verif ensures 0 <= result && result < n
bucket :: proc(k, n: int) -> int { return k %% n }

find_in :: proc(l: ^Entry, k: int) -> Maybe(int) {
	if l == nil do return nil
	if l.key == k do return l.value
	return find_in(l.next, k)
}

// @Verif requires len(data) > 0
find :: proc(data: []^Entry, k: int) -> Maybe(int) { return find_in(data[bucket(k, len(data))], k) }

// @Verif ensures forall o: int :: find_in(result, o) == (nil if o == k else find_in(l, o))
without :: proc(l: ^Entry, k: int) -> ^Entry {
	if l == nil do return nil
	if l.key == k do return without(l.next, k)
	return new_clone(Entry{l.key, l.value, without(l.next, k)})
}

// @Verif requires len(data) > 0
// @Verif ensures forall o: int :: find(data, o) == (nil if o == k else old(find(data, o)))
remove :: proc(data: []^Entry, k: int) {
	b := bucket(k, len(data))
	data[b] = without(data[b], k)
}

// @Verif requires len(data) > 0
// @Verif ensures forall o: int :: find(data, o) == (v if o == k else old(find(data, o)))
add :: proc(data: []^Entry, k, v: int) {
	b := bucket(k, len(data))
	data[b] = new_clone(Entry{k, v, without(data[b], k)})
}

/* @Verif
// Every entry is where bucket() says.
is_table :: pred(data: []^Entry) -> bool { len(data) > 0 && forall i in 0..<len(data), k: int :: find_in(data[i], k) != nil ==> bucket(k, len(data)) == i }
*/

// The last entry first, so that at the end the first one with a key counts, as before
// @Verif requires len(data) > 0
// @Verif ensures forall o: int :: find(data, o) == (find_in(l, o) if find_in(l, o) != nil else old(find(data, o)))
add_all :: proc(data: []^Entry, l: ^Entry) {
	if l == nil do return
	add_all(data, l.next)
	add(data, l.key, l.value)
}

// @Verif requires is_table(data) && len(data) < 1 << 60
// @Verif ensures len(result) > len(data) && forall k: int :: find(result, k) == find(data, k)
grow :: proc(data: []^Entry) -> []^Entry {
	larger := make([]^Entry, 2 * len(data) + 1)
	// @Verif invariant forall k: int :: find(larger, k) == (find(data, k) if bucket(k, len(data)) < i else nil)
	for l, i in data do add_all(larger, l)
	return larger
}
