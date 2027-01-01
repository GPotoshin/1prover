package other_packages

import "core:time"
import runes "core:unicode/utf8"

// @Verif is_plain :: pred(b: u8) -> bool { b < runes.RUNE_SELF }

// @Verif
// ensures is_plain(result)
plain_wrong :: proc(b: u8) -> u8 { return b }

// The second line counts as well.
// @Verif requires b > 0
// ensures result <= runes.RUNE_SELF
limit_wrong :: proc(b: u8) -> u8 { return b }

// @Verif
// requires d >= 0
// ensures result < time.Hour
duration_wrong :: proc(d: time.Duration) -> time.Duration { return d }

// @Verif
// ensures result == time.Month.May
month_wrong :: proc(early: bool) -> time.Month { return .April if early else .May }

// @Verif
// ensures result == 1000 * time.Millisecond
unit_wrong :: proc() -> time.Duration { return time.Minute }
