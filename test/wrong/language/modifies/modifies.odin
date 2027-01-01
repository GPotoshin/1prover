package modifies

// A write to any other place breaks the modifies, also one through another name, in a part, in what is called or only for a moment.

// @Verif requires i in 0..<len(a) && j in 0..<len(a)
// @Verif modifies a[i], a[j]
// @Verif ensures a[i] == old(a[j]) && a[j] == old(a[i])
swap :: proc(a: []int, i, j: int) { a[i], a[j] = a[j], a[i] }

// @Verif requires i in 0..<len(a) && j in 0..<len(a)
// @Verif modifies a[i]
swap_wrong :: proc(a: []int, i, j: int) { a[i], a[j] = a[j], a[i] }

// Only the cell 0 is allowed, and it writes another one for a moment
// @Verif requires len(a) > 1
// @Verif modifies a[0]
for_a_moment_wrong :: proc(a: []int) {
	before := a[1]
	a[1] = 5
	a[1] = before
	a[0] = 1
}

// i isn't the i of the beginning
// @Verif requires len(a) > 2 && n == 1
// @Verif modifies a[n]
moved_wrong :: proc(a: []int, n: int) {
	n := n + 1
	a[n] = 1
}

// @Verif requires 0 <= lo && lo <= hi && hi <= len(a)
// @Verif modifies a[lo:hi]
// @Verif ensures forall k in lo..<hi :: a[k] == 0
// @Verif ensures forall k in 0..<lo :: a[k] == old(a[k])
clear_part :: proc(a: []int, lo, hi: int) {
	for i in lo..<hi do a[i] = 0
}

// @Verif requires 0 <= lo && lo <= hi && hi < len(a)
// @Verif modifies a[lo:hi]
clear_part_wrong :: proc(a: []int, lo, hi: int) {
	for i in lo..=hi do a[i] = 0
}

// @Verif requires 0 <= lo && lo <= hi && hi < len(a)
// @Verif modifies a[lo:hi]
in_a_part_wrong :: proc(a: []int, lo, hi: int) {
	part := a[lo:hi + 1]
	for &x in part do x = 1
}

// @Verif requires len(a) > 3
// @Verif ensures a[3] == old(a[3])
caller_wrong :: proc(a: []int) { swap(a, 0, 3) }

// @Verif requires len(a) > 9
// @Verif modifies a[2:6]
caller_of_part_wrong :: proc(a: []int) { clear_part(a[1:9], 1, 6) }

// a proc without a modifies can write all that it gets
// @Verif ensures true
anything :: proc(a: []int) { for &x in a do x = 0 }

// @Verif requires len(a) > 9
// @Verif modifies a[2:6]
gives_more_wrong :: proc(a: []int) { anything(a[2:7]) }

helper :: proc(a: []int) { a[0] = 1 }

Account :: struct { balance, limit: int, history: [4]int }

// @Verif modifies account.balance
pay_wrong :: proc(account: ^Account, n: int) { account.limit = n }

// @Verif modifies m[key]
// @Verif ensures key in m && forall k: int :: k != key ==> (k in m) == (k in old(m))
put :: proc(m: ^map[int]int, key: int) { m[key] = 1 }

// @Verif modifies m[key]
// @Verif ensures key not_in m
drop :: proc(m: ^map[int]int, key: int) { delete_key(m, key) }

// @Verif modifies m[key]
put_wrong :: proc(m: ^map[int]int, key: int) { m[key + 1] = 1 }

// @Verif requires 5 in m
// @Verif ensures 5 in m
put_and_drop_wrong :: proc(m: ^map[int]int) { put(m, 6); drop(m, 5) }

// @Verif modifies n
no_place_wrong :: proc(a: []int, n: int) { }

// @Verif modifies a[0] + 1
no_place_2_wrong :: proc(a: []int, n: int) { a[0] = 1 }
