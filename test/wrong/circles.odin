package wrong

// Procedures that call each other and never return. What they promise is never broken, but nothing may follow from it.

// @Verif ensures false
same1 :: proc(n: int) -> int { return same2(n) }
// @Verif ensures false
same2 :: proc(n: int) -> int { return same1(n) }

// Down by one, and up again
// @Verif requires 0 <= n && n < 100
// @Verif ensures n == 0
down :: proc(n: int) -> int { return up(n - 1) if n > 0 else 0 }
// @Verif requires 0 <= n && n < 100
// @Verif ensures n == 99
up :: proc(n: int) -> int { return down(n + 1) if n < 99 else 0 }

// The parameters change places.
// @Verif requires 0 <= x && x < 100 && 0 <= y && y < 100
// @Verif ensures x == 0 || y == 0
turn1 :: proc(x, y: int) -> int { return turn2(y, x - 1) if x > 0 else 0 }
// @Verif requires 0 <= x && x < 99 && 0 <= y && y < 100
// @Verif ensures y == 0
turn2 :: proc(y, x: int) -> int { return turn1(y, x + 1) if y > 0 else 0 }

// One way around ends, the other one doesn't.
// @Verif requires 0 <= n
// @Verif ensures n <= 5
three1 :: proc(n: int) -> int { return three2(n) + three3(n) }
// @Verif requires 0 <= n
// @Verif ensures n <= 6
three2 :: proc(n: int) -> int { return three1(n - 1) if n > 0 else 0 }
// @Verif requires 0 <= n
// @Verif ensures n <= 5
three3 :: proc(n: int) -> int { return three1(n) if n > 5 else 0 }

// Only one of them says that something gets smaller.
// @Verif requires 0 <= n && n < 100
// @Verif ensures n == 0
// @Verif decreases n
said :: proc(n: int) -> int { return unsaid(n - 1) if n > 0 else 0 }
// @Verif requires 0 <= n && n < 99
// @Verif ensures false
unsaid :: proc(n: int) -> int { return said(n + 1) }

// Both have the same requires about a name that isn't the same parameter for them, and the third one has other names.
// @Verif requires 0 <= n && n < 100 && 0 <= m && m < 100
// @Verif ensures n == 0 || m == 0
swap1 :: proc(n, m: int) -> int { return swap2(n - 1, m) if n > 0 else 0 }
// @Verif requires 0 <= n && n < 100 && 0 <= m && m < 99
// @Verif ensures n == 0
swap2 :: proc(m, n: int) -> int { return swap3(m + 1, n - 1) if n > 0 else 0 }
// @Verif requires 0 < k && k < 100 && 0 <= l && l < 99
// @Verif ensures false
swap3 :: proc(k, l: int) -> int { return swap1(k, l + 1) }

/* @Verif
same_wrong :: lemma(n: int) { ensures 1 == 2 assert same1(n) == 0 }
down_wrong :: lemma() { ensures 1 == 2 assert down(5) == 0 }
turn_wrong :: lemma() { ensures 1 == 2 assert turn1(3, 3) == 0 }
three_wrong :: lemma() { ensures 1 == 2 assert three1(7) == 0 }
said_wrong :: lemma() { ensures 1 == 2 assert said(5) == 0 }
swap_wrong :: lemma() { ensures 1 == 2 assert swap1(3, 3) == 0 }
*/
