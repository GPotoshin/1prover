package base64

import "core:encoding/base64"
import "core:fmt"

main :: proc() {
	context.allocator = context.temp_allocator
	for length in 0..<300 {
		bytes := make([]u8, length)
		for &byte, i in bytes do byte = u8(i * i + 31 * length)
		text := encode(string(bytes))
		assert(text == base64.encode(bytes))
		assert(decode(text) == string(bytes))
	}
	for text in ([]string{"", "f", "fo", "foo", "foob", "fooba", "foobar"}) do fmt.println(encode(text), "is", decode(encode(text)))
}
