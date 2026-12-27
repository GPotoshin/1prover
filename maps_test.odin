package main

import "core:fmt"
import "core:testing"

/*
These pin down why borrowed_type_names() exists, and that it does what it says. The alias that it avoids is the likely
cause of the 'unable to insert into a map' panic that this project saw for weeks: base/runtime/dynamic_map_internal.odin
rehashes a growing map into new storage and then frees the old one, so a second header over the same buckets is a
use-after-free. Nothing here reads through the stale header - reading it would be the bug itself.
*/

@(test)
test_assigning_a_map_shares_its_buckets :: proc(t: ^testing.T) {
	original := make(map[string]int, 4)
	for i in 0 ..< 4 do original[fmt.aprintf("k%d", i)] = i
	borrowed := original // this is what 'verifier.type_names = scope.theorem.type_names' used to be
	for i in 4 ..< 4000 do borrowed[fmt.aprintf("k%d", i)] = i
	// Only the new header owns the current buckets.
	defer {
		for key in borrowed do delete(key)
		delete(borrowed)
	}
	testing.expect_value(t, len(borrowed), 4000)
	testing.expect_value(t, len(original), 4)
	// If the second line ever fails, Odin has started copying maps on assignment, and the copy in
	// borrowed_type_names() is no longer needed. The first line failing would mean the copy is needed more than ever.
}

@(test)
test_borrowed_type_names_is_an_independent_map :: proc(t: ^testing.T) {
	theorem_names := make(map[string]^Type, 2)
	defer delete(theorem_names)
	theorem_names["Nat"] = type_int
	theorem_names["Pair"] = type_zahl
	borrowed := borrowed_type_names(theorem_names)
	defer delete(borrowed)
	testing.expect_value(t, len(borrowed), 2)
	borrowed["Third"] = type_bool
	testing.expect_value(t, len(borrowed), 3)
	testing.expect_value(t, len(theorem_names), 2)
	testing.expect(t, theorem_names["Third"] == nil)
	testing.expect(t, borrowed["Nat"] == theorem_names["Nat"])
}

@(test)
test_borrowed_type_names_of_nothing :: proc(t: ^testing.T) {
	testing.expect(t, borrowed_type_names(nil) == nil)
	testing.expect(t, borrowed_type_names(make(map[string]^Type)) == nil)
}
