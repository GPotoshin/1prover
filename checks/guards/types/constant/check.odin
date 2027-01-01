package main

// @Verif ensures result == 2
literal :: proc() -> int { return (1 << 64) >> 63 }

// @Verif ensures result == 0
literal_wrong :: proc() -> int { return (1 << 64) >> 63 }

main :: proc() { assert(literal() == 2) }
