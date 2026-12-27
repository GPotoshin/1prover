package string_hex_encoding

import "core:fmt"

// Bytes to hexadecimal digits and back: two digits for every byte, the larger one first, with the
// letters in capitals. The run encodes a few strings, and the same bytes come back out of them.
// odin run test/toccata/string_hex_encoding
main :: proc() {
	for s in ([]string{"", "Odin", "hello", "\x00\x01\xfe\xff"}) {
		t := encode(s)
		fmt.printf("%q -> %s\n", s, t)
		assert(len(t) == 2 * len(s))
		assert(decode(t) == s)
	}
	assert(encode("Odin") == "4F64696E")
	assert(decode("00FF") == "\x00\xff")

	// one digit on its own, from both ends of the range
	assert(digit(0) == '0' && digit(9) == '9' && digit(10) == 'A' && digit(15) == 'F')
	assert(value('0') == 0 && value('9') == 9 && value('A') == 10 && value('F') == 15)
	assert(value(digit(13)) == 13)

	// this one has an assert of its own in it, that the two are each other's inverse
	decode_encode("round trip")
}
