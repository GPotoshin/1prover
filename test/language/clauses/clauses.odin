/*
Everything that clauses can say, in one file that runs and that is proved:

	./1prover test/language/clauses -all

A clause is a comment that begins with @Verif: above a procedure, or inside of it above a loop or a line. In it are Odin's own expressions,
and a few words more:

	result                    what is returned, if the results have no names
	a ==> b                   if a then b. Weaker than && and ||, so 'a && b ==> c' is '(a && b) ==> c'
	forall i in 0..<n :: P    P is true for each of them. 'exists' is the same for at least one
	old(x)                    what x was at the beginning of the procedure
	#Real P                   P is about the exact numbers, and nothing is rounded in it. '@Verif @Real' says it for the whole comment
	Nat, Zahl, Real           numbers without a limit: from 0 on, below 0 too, and fractions. An int overflows in a clause as it does in Odin

Most programs only need 'requires' and 'ensures'. What is true in a loop is found without you.
*/
package clauses

// 'requires' is what has to be true before a call, 'ensures' what is true after it.
// @Verif requires 0 <= x && x <= 1_000_000
// @Verif ensures result >= 0 && result * result <= x && x < (result + 1) * (result + 1)
root :: proc(x: int) -> int {
	r := 0
	for (r + 1) * (r + 1) <= x do r += 1
	return r
}

// Results with names are called by their names.
// @Verif ensures ok ==> 0 <= at && at < len(a) && a[at] == x
// @Verif ensures !ok ==> forall i in 0..<len(a) :: a[i] != x
find :: proc(a: []int, x: int) -> (at: int, ok: bool) {
	for y, i in a do if y == x do return i, true
	return
}

// Something that changes: say what it is now, and that the rest is as it was.
// @Verif requires 0 <= i && i < len(a) && 0 <= j && j < len(a)
// @Verif ensures a[i] == old(a[j]) && a[j] == old(a[i])
// @Verif ensures forall k in 0..<len(a) :: k != i && k != j ==> a[k] == old(a[k])
swap :: proc(a: []int, i, j: int) { a[i], a[j] = a[j], a[i] }

// is_sorted and is_permutation are there already, the others are listed in built_in.1prover.
// @Verif ensures is_sorted(a) && is_permutation(a, old(a))
sort :: proc(a: []int) {
	for i in 1..<len(a) do for j := i; j > 0 && a[j - 1] > a[j]; j -= 1 do a[j - 1], a[j] = a[j], a[j - 1]
}

/* @Verif
// Words of your own are preds, and they may call themselves. One without '-> type' is true or false.
is_power_of_two :: pred(x: Zahl) { x == 1 || x > 1 && x % 2 == 0 && is_power_of_two(x / 2) }

// This one overflows exactly when the code does, because it calculates with int. With '-> Zahl' it would be exact.
sum :: pred(a: []int, n: int) -> int { 0 if n <= 0 else sum(a, n - 1) + a[n - 1] }
*/

// @Verif ensures result == sum(a, len(a))
sum_of :: proc(a: []int) -> int {
	total := 0
	for x in a do total += x
	return total
}

/* @Verif
// A lemma is always true. The proofs below it use it by themselves if it helps, and it is proved by induction by itself.
triangle :: pred(n: Nat) -> Nat { 0 if n == 0 else triangle(n - 1) + n }
triangle_is_right :: lemma(n: Nat) { ensures 2 * triangle(n) == n * (n + 1) }
triangle_grows :: lemma(m, n: Nat) { requires m <= n ensures triangle(m) <= triangle(n) }
*/

Account :: struct {
	money: int,
	is_open: bool,
}

// What a pointer points to can change too. 'old(account^)' would be all of it.
// @Verif requires account.is_open && 0 < amount && amount <= account.money
// @Verif ensures account.money == old(account.money) - amount && account.is_open
take :: proc(account: ^Account, amount: int) { account.money -= amount }

// The exact numbers in clauses: Zahl(x) around one of the numbers is enough, then everything in this calculation is exact.
// @Verif ensures ok == (Zahl(x) + y <= 255)
// @Verif ensures ok ==> sum == x + y
add :: proc(x, y: u8) -> (sum: u8, ok: bool) {
	sum = x + y
	return sum, sum >= x
}

// Only if a proof fails: what is true whenever the loop on the next line begins again, and what gets smaller in each round.
// @Verif requires a > 0 && b > 0
// @Verif ensures result > 0 && a % result == 0 && b % result == 0
gcd :: proc(a, b: int) -> int {
	x, y := a, b
	// @Verif invariant x > 0 && y >= 0 && forall d in 1..=x :: x % d == 0 && y % d == 0 ==> a % d == 0 && b % d == 0
	// @Verif decreases y
	for y != 0 do x, y = y, x % y
	return x
}

// The code rounds and the clause doesn't. An f64 has 53 bits, so this is how large the error of one addition can be.
// @Verif requires #Real abs(x) <= 1e300 && abs(y) <= 1e300
// @Verif ensures #Real abs(result - (x + y)) <= abs(x + y) / (1 << 53)
plus :: proc(x, y: f64) -> f64 { return x + y }

/* @Verif @Real
no_detour :: lemma(x, y: f64) { ensures abs(x + y) <= abs(x) + abs(y) }
*/

main :: proc() {
	assert(root(10) == 3)
	assert(gcd(12, 18) == 6)
	a := [?]int{3, 1, 2}
	sort(a[:])
	assert(a == {1, 2, 3})
	assert(sum_of(a[:]) == 6)
	_, ok := add(200, 100)
	assert(!ok)
	assert(plus(0.1, 0.2) != 0.3)
}
