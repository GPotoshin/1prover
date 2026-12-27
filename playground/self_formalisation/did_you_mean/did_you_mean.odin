package self_dym

import "core:fmt"
import "core:strings"

/* @Verif
ensures result == "" || strings.has_prefix(result, ", did you mean '")
*/
did_you_mean :: proc(name: string, known: ..[]string) -> string {
	best, fewest := "", 2 if len(name) < 4 else max(2, len(name) / 3) + 1
	for names in known do for other in names do if other != "" && other[0] != '#' && other != name {
		if wrong := strings.levenshtein_distance(name, other, context.temp_allocator); wrong < fewest do best, fewest = other, wrong
	}
	return fmt.tprintf(", did you mean '%s'?", best) if best != "" else ""
}
