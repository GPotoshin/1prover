package hash_table

import "core:fmt"

// A table of what a key stands for: a list for every place, and the first entry with a key is the
// one that counts. So a key that is added twice gives the newer value, and removing one leaves the
// others where they were. find says nothing at all when the key isn't there.
// odin run test/toccata/hash_table
main :: proc() {
	// find, with the Maybe of Odin taken apart
	look :: proc(table: []^Entry, k: int) -> (value: int, found: bool) {
		if v, ok := find(table, k).?; ok do return v, true
		return 0, false
	}

	table := make([]^Entry, 4)
	assert(table[0] == nil && table[3] == nil)
	add(table, 1, 10)
	add(table, 5, 50)
	add(table, 9, 90)
	add(table, 1, 11) // the same key again, and the newer value is the one that counts
	fmt.println(look(table, 1), look(table, 5), look(table, 9))
	v, ok := look(table, 1)
	assert(ok && v == 11)
	_, missing := look(table, 2)
	assert(!missing)

	// the place of a key is a remainder, so a key that is below 0 is still in the table
	assert(bucket(-3, 4) == 1 && bucket(7, 4) == 3 && find(table, -3) == nil)

	// removing takes only that key away
	remove(table, 5)
	_, gone := look(table, 5)
	assert(!gone)
	v, ok = look(table, 1)
	assert(ok && v == 11)

	// a larger table keeps every answer it had
	larger := grow(table)
	v, ok = look(larger, 9)
	assert(len(larger) > len(table) && ok && v == 90)
	_, still_gone := look(larger, 5)
	assert(!still_gone)
	fmt.println(len(table), "buckets became", len(larger), "and everything is still found")
}
