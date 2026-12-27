package wrong

X: u8 : 200
Y: i32 : 2_000_000_000
SMALL: u8 : 1
ONE :: 1
BIG :: 1 << 64
HALF: f32 : 0.1
LETTER :: 'z'

// Until 26 December 2026 a constant forgot its type, and x << n was exact if x was known.

// @Verif ensures result == 300
typed1_wrong :: proc() -> int { x := X; x += 100; return int(x) }

// @Verif ensures result == 4_000_000_000
typed2_wrong :: proc() -> int { y := Y; y *= 2; return int(y) }

// @Verif ensures result == 300
typed3_wrong :: proc() -> int { Z: u8 : 200; x := Z; x += 100; return int(x) }

// @Verif ensures result == 256
typed4_wrong :: proc(n: uint) -> int { x := SMALL; return int(x << 8) }

// @Verif ensures result == 0
big_wrong :: proc() -> int { return BIG >> 63 }

// @Verif ensures result > 0
one_wrong :: proc() -> int { x := ONE; return x << 64 }

// @Verif ensures result >= 1
power_wrong :: proc(n: uint) -> int { return 1 << n }

// @Verif ensures !result
half_wrong :: proc() -> bool { x := HALF; return f64(x) != 0.1 }

// @Verif ensures result == 122 + 4_294_967_296
rune_wraps_wrong :: proc() -> int { c := LETTER; c += 2_147_483_647; c += 2_147_483_647; c += 2; return int(c) }

// @Verif ensures result != 0
one_bit_wrong :: proc(i: uint) -> u32 { x: u32 = 1 << i; return x }

// @Verif ensures result == -1
shifted_right_wrong :: proc(x: u8) -> int { return int(u8((int(x) + 256) >> 8 - 2)) }

// @Verif ensures result == 256
shifted_right2_wrong :: proc(x: u8) -> int { return int(u8((int(x) + 256) >> 8 + 255)) }

// An untyped default keeps the type of its expression, including a rune.
// @Verif requires r == 97
// @Verif ensures result == 2147483697
rune_default_wrong :: proc(r := 'a') -> int { return int(r + 2147483600) }
