package dyck

import "core:fmt"

// odin run test/toccata/dyck
main :: proc() {
	word :: proc(text: string) -> (w: ^Word) {
		#reverse for c in text do w = new_clone(Word{.L if c == '(' else .R, w})
		return
	}
	for text in ([]string{"", "()", "(())()", "()(()())"}) do assert(is_dyck_word(word(text)))
	for text in ([]string{"(", ")", "())", "(()", ")("}) do assert(!is_dyck_word(word(text)))
	fmt.println("ok")
}
