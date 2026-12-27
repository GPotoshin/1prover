package bit_fields

import "core:fmt"

// odin run test/toccata/bit_fields
main :: proc() {
	x: u64 = 0xdead_beef_1234_5678
	fmt.printfln("%x %x", get_field(x, 32, 16), set_field(x, 32, 16, 0xcafe))
	assert(get_field(x, 32, 16) == 0xbeef && set_field(x, 32, 16, 0xcafe) == 0xdead_cafe_1234_5678)
	assert(get_field(x, 0, 64) == x && get_field(set_field(x, 63, 1, 0), 63, 1) == 0)
}
