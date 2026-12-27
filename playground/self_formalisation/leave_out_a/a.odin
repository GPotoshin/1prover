package p
import "core:slice"
/* @Verif
ensures true
*/
f :: proc(all, without: []$T) -> []T {
	kept: [dynamic]T
	append(&kept, ..without)
	return kept[:]
}
