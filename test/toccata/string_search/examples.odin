package string_search

import "core:fmt"

// odin run test/toccata/string_search
main :: proc() {
	text := "the quick brown fox jumps over the lazy dog"
	assert(search1("quick", text) == 4)
	assert(search2("quick", text) == 4)
	assert(search("quick", text, make_table("quick")) == 4)

	assert(search1("the", text) == 0)
	assert(search("the", text, make_table("the")) == 0)

	assert(search1("cat", text) == -1)
	assert(search2("cat", text) == -1)
	assert(search("cat", text, make_table("cat")) == -1)

	// The last place a pattern of this text can be at
	assert(search1("dog", text) == 40)
	assert(search("dog", text, make_table("dog")) == 40)

	fmt.println("string_search:", search("quick", text, make_table("quick")), search("cat", text, make_table("cat")))
}
