package main

// @Verif ensures result == 255
correct :: proc(x: u8) -> int {
	y := (int(x) + 256) >> 8
	return int(u8(y - 2))
}

// @Verif ensures result == -1
shift_wrong :: proc(x: u8) -> int {
	y := (int(x) + 256) >> 8
	return int(u8(y - 2))
}

// @Verif ensures result == 0
negative :: proc(x: u8) -> int {
	y := (-256 - int(x)) >> 9
	return int(u8(y + 257))
}

// @Verif ensures result == 256
negative_wrong :: proc(x: u8) -> int {
	y := (-256 - int(x)) >> 9
	return int(u8(y + 257))
}

main :: proc() {
	for i in 0..<256 {
		x := u8(i)
		assert(correct(x) == 255 && shift_wrong(x) == 255)
		assert(negative(x) == 0 && negative_wrong(x) == 0)
	}
}
