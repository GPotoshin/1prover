package other_packages

// The constants, types and enums of other packages, also the ones of Odin. The lines below one with @Verif belong to it, if they begin like a clause.

import "core:math"
import "core:time"
import runes "core:unicode/utf8"
import few "limits"

TWO_BYTES :: runes.RUNE_SELF * 16

Meeting :: struct {
	month: time.Month,
	takes: time.Duration,
}

// @Verif is_plain :: pred(b: u8) -> bool { b < runes.RUNE_SELF }

// @Verif
// ensures result == is_plain(b)
// ensures result == (b < 128)
is_ascii :: proc(b: u8) -> bool { return b < runes.RUNE_SELF }

// @Verif ensures result == 2048
first_with_three :: proc() -> int { return TWO_BYTES }

// @Verif
// ensures result == '\ufffd' && result < runes.MAX_RUNE
replacement :: proc() -> rune { return runes.RUNE_ERROR } // which is unicode.RUNE_ERROR there

// @Verif
// ensures result == time.Month.March
// ensures int(result) == 3
third :: proc() -> time.Month { return .March }

// @Verif
// This line says nothing that has to be proved.
// requires 0 <= n && n <= 1000
// ensures result == time.Duration(n) * time.Second
// ensures result % 1_000_000_000 == 0
seconds :: proc(n: int) -> time.Duration { return time.Duration(n) * time.Second }

// @Verif
// ensures result.takes == time.Hour && result.month == .May
long :: proc() -> Meeting { return {month = time.Month(5), takes = 60 * time.Minute} }

// @Verif
// ensures result > 3.14 && result < 3.15
half_a_circle :: proc() -> f64 { return math.PI }

// @Verif
// requires few.is_small(x)
// ensures result < few.ABOVE
next :: proc(x: int) -> int { return few.next(x) }
