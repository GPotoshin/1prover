package modifies

// Every write that a caller can see is at one of the places of the modifies, as they were at the beginning. So the caller knows all others.

// @Verif requires i in 0..<len(a) && j in 0..<len(a)
// @Verif modifies a[i], a[j]
// @Verif ensures a[i] == old(a[j]) && a[j] == old(a[i])
swap :: proc(a: []int, i, j: int) { a[i], a[j] = a[j], a[i] }

// @Verif requires i in 0..<len(a) && j in 0..<len(a) && i == j
// @Verif modifies a[i]
same :: proc(a: []int, i, j: int) { a[j] = 1 }

// @Verif requires 0 <= lo && lo <= hi && hi <= len(a)
// @Verif modifies a[lo:hi]
// @Verif ensures forall k in lo..<hi :: a[k] == 0
// @Verif ensures forall k in 0..<lo :: a[k] == old(a[k])
clear_part :: proc(a: []int, lo, hi: int) {
	for i in lo..<hi do a[i] = 0
}

// @Verif requires 0 <= lo && lo <= hi && hi <= len(a)
// @Verif modifies a[lo:hi]
in_a_part :: proc(a: []int, lo, hi: int) {
	part := a[lo:hi]
	for &x in part do x = 1
}

// @Verif requires len(a) > 3
// @Verif ensures a[2] == old(a[2]) && a[0] == old(a[3])
caller :: proc(a: []int) { swap(a, 0, 3) }

// @Verif requires len(a) > 9
// @Verif modifies a[2:6]
// @Verif ensures a[7] == old(a[7]) && a[3] == 0
caller_of_part :: proc(a: []int) { clear_part(a[1:9], 1, 5) }

// a proc without a modifies can write all that it gets
// @Verif ensures true
anything :: proc(a: []int) { for &x in a do x = 0 }

// @Verif requires len(a) > 9
// @Verif modifies a[2:6]
gives_part :: proc(a: []int) { anything(a[2:6]) }

helper :: proc(a: []int) { a[0] = 1 }

// @Verif requires len(a) > 9
// @Verif modifies a[2:3]
with_helper :: proc(a: []int) { helper(a[2:3]) }

Account :: struct { balance, limit: int, history: [4]int }

// @Verif requires n in 0..<1000 && account.balance in 0..<1000
// @Verif modifies account.balance
// @Verif ensures account.balance == old(account.balance) + n && account.limit == old(account.limit)
pay :: proc(account: ^Account, n: int) { account.balance += n }

// @Verif requires i in 0..<4
// @Verif modifies account.history[i]
// @Verif ensures forall k in 0..<4 :: k != i ==> account.history[k] == old(account.history[k])
note :: proc(account: ^Account, i: int) { account.history[i] = 1 }

// @Verif ensures result == 7
use_account :: proc() -> int {
	account := Account{balance = 1, limit = 7}
	pay(&account, 3)
	note(&account, 2)
	return account.limit + account.history[1]
}

// @Verif modifies m[key]
// @Verif ensures key in m && forall k: int :: k != key ==> (k in m) == (k in old(m))
put :: proc(m: ^map[int]int, key: int) { m[key] = 1 }

// @Verif modifies m[key]
// @Verif ensures key not_in m
drop :: proc(m: ^map[int]int, key: int) { delete_key(m, key) }

// @Verif requires 5 in m
// @Verif ensures 5 in m
put_and_drop :: proc(m: ^map[int]int) { put(m, 6); drop(m, 7) }
