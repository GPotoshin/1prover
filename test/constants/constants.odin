package constants

X: u8 : 200
Y: i32 : 2_000_000_000
SMALL: u8 : 1
ONE :: 1
BIG :: 1 << 64
LIMIT :: u8(200)
MASK :: 1 << 5 - 1
ALL: u64 : 0xffff_ffff_ffff_ffff
HALF: f32 : 0.1
LETTER :: 'z'
IS_BIG :: MASK > 30
TOP :: 1 << 63

// A constant with a type has it wherever it is used, and one without a type is exact until it meets one.

// @Verif ensures result == 44
typed1 :: proc() -> int { x := X; x += 100; return int(x) }

// @Verif ensures result == 0
typed4 :: proc() -> int { x := SMALL; return int(x << 8) }

// @Verif ensures result == 2
big :: proc() -> int { return BIG >> 63 }

// @Verif ensures result == 0
one :: proc() -> int { x := ONE; return x << 64 }

// @Verif requires n < 63
// @Verif ensures result >= 1
power :: proc(n: uint) -> int { return 1 << n }

// @Verif ensures result == (x / 16) % 2
bit :: proc(x: u8) -> u8 { return (x >> 4) & 1 }

// @Verif requires i < 8
// @Verif ensures result == (x & (1 << i) != 0)
has_bit :: proc(x: u8, i: uint) -> bool { return x & (1 << i) != 0 }

// @Verif ensures result == 'b'
letter :: proc() -> int { return int('a' + 1) }

// @Verif ensures result == 44
limit :: proc() -> u8 { x := LIMIT; return x + 100 }

// @Verif ensures result == 31
mask :: proc() -> int { return MASK }

// @Verif ensures result == 0
overflows :: proc() -> u64 { x := ALL; return x + 1 }

// @Verif ensures result == ALL
all :: proc() -> u64 { return 0xffff_ffff_ffff_ffff }

// @Verif ensures result
half :: proc() -> bool { x := HALF; return f64(x) != 0.1 }

// @Verif ensures result == 0x100000000 + 122 - 0x100000000
rune_wraps :: proc() -> int { c := LETTER; c += 2_147_483_647; c += 2_147_483_647; c += 2; return int(c) }

// @Verif ensures result
is_big :: proc() -> bool { return IS_BIG }

// @Verif ensures result == TOP
top :: proc() -> u64 { return TOP }

// @Verif ensures result == u32(1) << i
one_bit :: proc(i: uint) -> u32 { return 1 << i }

// @Verif requires i < 32
// @Verif ensures result != 0
one_bit_there :: proc(i: uint) -> u32 { x: u32 = 1 << i; return x }

// @Verif requires i < 8
// @Verif ensures result & (1 << i) != 0
with_bit :: proc(x: u8, i: uint) -> u8 { y := x; y |= 1 << i; return y }

// @Verif requires i < 8
// @Verif ensures result & (1 << i) == 0
without_bit :: proc(x: u8, i: uint) -> u8 { return x &~ (1 << i) }

// @Verif ensures result == x + (1 if b else 2)
one_or_two :: proc(x: u8, b: bool) -> u8 { return x + (1 if b else 2) }

// @Verif requires n <= 62
// @Verif ensures result == 1 << n
int_power :: proc(n: uint) -> int { x := 1; return x << n }

// @Verif ensures result == (1 << n) - 1
int_mask :: proc(n: uint) -> int { return (1 << n) - 1 }

// @Verif requires r == 97
// @Verif ensures result == -2147483599
rune_default :: proc(r := 'a') -> int { return int(r + 2147483600) }
