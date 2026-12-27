package self_report

import "core:strings"
import "core:time"

Spot :: struct {
	time: time.Duration,
	name, place, what: string,
}

Source_File :: struct {
	path: string,
	first_line, last_line: int,
}

/* @Verif
ensures result == (strings.has_suffix(name, ".odin") || strings.has_suffix(name, ".odin-prover"))
*/
is_source :: proc(name: string) -> bool {
	return strings.has_suffix(name, ".odin") || strings.has_suffix(name, ".odin-prover")
}

/* @Verif
ensures result >= 1 || source.first_line > line
*/
line_in_file :: proc(source: ^Source_File, line: int) -> int {
	return line if source == nil else line - source.first_line + 1
}

/* @Verif
requires s != nil
ensures s.time >= old(s.time) && s.time >= t
*/
note_time_pure :: proc(s: ^Spot, t: time.Duration, name, place, what: string) {
	if t > s.time {
		s.time = t
		s.name = name
		s.place = place
		s.what = what
	}
}

/* @Verif
requires line >= 0 && first_line >= 1 && line >= first_line
ensures result >= 1
*/
line_in_file_scalar :: proc(first_line, line: int) -> int {
	return line - first_line + 1
}
