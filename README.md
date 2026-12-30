> **DISCLAIMER: This project is 100% VIBECODED. It was built for recreational purposes during vacations. It is experimental, unfinished, and not suitable for production, safety-critical, security, academic, or commercial use. Do not rely on its proofs without independent review.**

# 1prover

A verifier for [Odin](https://odin-lang.org/). You write what a procedure promises in `@Verif` comments, the prover executes the procedure symbolically and asks Z3 whether every path keeps the promise. Everything below is a real contract that this binary proves today, and the `text` blocks are what it answered.

```sh
make release
./1prover test/max.odin -all      # proved
```

[Suite results](test/STATUS.md) · [Architecture](ARCHITECTURE.md) · [Odin's own library, proved](collections/README.md) · [The verifier proved by itself](1prover_formalisation/FRICTIONS.md)

## A first contract

`ensures` is about the return value, `requires` about what the caller may assume. Nothing is written about `a` and `b` beyond that, and the prover covers both branches.

```odin
/* @Verif
ensures (max(a, b) == a && a > b) || (max(a, b) == b && a <= b)
*/
max :: proc(a, b: int) -> int {
    if a > b do return a
    return b
}
```

## Slices, positions and `old`

A slice carries its length into the clauses, so a bound is a `requires` like any other. `old(a)` is the slice as it was on entry, and `forall` is a claim about every index. `is_permutation` is built in.

```odin
/* @Verif
requires i in 0..<len(a) && i in 0..<len(a)
ensures a[i] == old(a[j]) && a[j] == old(a[i])
ensures forall k in 0..<len(a) :: k != i && k != j ==> a[k] == old(a[k])
ensures is_permutation(old(a), a)
*/
swap :: proc(a: []int, i, j: int) {
    v := a[i]
    a[i] = a[j]
    a[j] = v
}
```

Both of the `requires` lines are checks, not assumptions: every call of `swap` has to establish them, and `swap` itself may then index without a bounds obligation.

## Loops: you say what ends, it works out the rest

The only thing written here is the measure. The invariants that the search needs were never written down: `-inferred` prints them.

```odin
/* @Verif
is_sorted :: pred(s) { forall i in 0..<len(s), j in i..<len(s) :: s[i] <= s[j] }
*/

/* @Verif
requires is_sorted(arr)
ensures -1 <= res && res < len(arr)
ensures res != -1 ==> arr[res] == key
ensures res == -1 ==> (forall k in 0..<len(arr) :: arr[k] != key)
*/
binary_search :: proc(arr: []int, key: int) -> (res: int) {
    low: int
    high := len(arr) - 1
    res = -1
    // @Verif decreases high - low + 1 if res == -1 else 0
    for low <= high && res == -1 {
        mid := low + (high - low) / 2
        if arr[mid] == key {
            res = mid
        } else if arr[mid] < key {
            low = mid + 1
        } else {
            high = mid - 1
        }
    }
    return
}
```

`./1prover test/binary_search.odin -inferred` says what it found, in its own words:

```text
test/binary_search.odin:21: found for binary_search: invariant -1 <= res (with 'res' being what the procedure returns at the end)
test/binary_search.odin:21: found for binary_search: invariant res < len(arr) (with 'res' being what the procedure returns at the end)
test/binary_search.odin:21: found for binary_search: invariant low isn't less than before the loop
test/binary_search.odin:21: found for binary_search: invariant !(arr[#cut] == key) && arr[#cut] < key, for what low has cut off
test/binary_search.odin:21: found for binary_search: invariant !(arr[#cut] == key) && !(arr[#cut] < key), for what high has cut off
```

Written-down invariants work the same way, and several can belong to one loop: [selection_sort](test/selection_sort.odin) carries two through its inner loop.

## Recursion, predicates and lemmas

`pred` is a function that only clauses use, with `if`/`else` and recursion of its own. `lemma` is a statement with a proof obligation, proved once and then used by name. `use` puts one into a proof, `assert` states something the prover has to confirm before going on.

```odin
/* @Verif
power :: pred(x, n: Zahl) -> Zahl { 1 if n <= 0 else x * power(x, n - 1) }
fits :: pred(x, n: Zahl) -> bool { forall k in 0..=n :: abs(power(x, k)) <= max(int) }

halve :: lemma(q, e: Zahl) {
    requires q >= 1 && e > 0
    ensures (2 * q) * (e / 2) == q * e - (q if e % 2 == 1 else 0)
}

factor_bound :: lemma(q, e: Nat) { requires 1 <= e ensures q <= q * e }
of_sum :: lemma(x: Zahl, n, m: Nat) { ensures power(x, n + m) == power(x, n) * power(x, m) }
*/

// @Verif requires 0 <= n && fits(x, n)
// @Verif ensures result == power(x, n)
fast_exp :: proc(x, n: int) -> int {
    if n == 0 do return 1
    half := n / 2
    r := fast_exp(x, half)
    // @Verif use of_sum(x, half, half)
    // @Verif assert 2 * half <= n && abs(power(x, 2 * half)) <= max(int)
    square := r * r
    if n % 2 == 0 do return square
    // @Verif assert n - 1 == 2 * half && power(x, n) == Zahl(square) * x
    return square * x
}
```

Two number types do the work that machine integers cannot: `Zahl` is a mathematical integer, so `power` never wraps, and `Nat` is a `Zahl` known to be at least zero, which is what makes `fits` meaningful.

## Ghosts: state that exists only in the proof

`ghost` declares a variable the code does not have: here `q` tracks which power `p` currently holds, which is what relates the loop to `power`. It is written before the loop and updated at the end of the body, and the lemmas it `use`s are the ones above, plus `halve` and `factor_bound`.

```odin
// @Verif requires 0 <= n && fits(x, 2 * Zahl(n))
// @Verif ensures result == power(x, n)
fast_exp_by_loop :: proc(x, n: int) -> int {
    r, p, e := 1, x, n
    // @Verif ghost q := Zahl(1)
    // @Verif invariant 0 <= e && e <= n && q >= 1 && q * e <= n && p == power(x, q) && r == power(x, n - q * e)
    for e > 0 {
        // @Verif use factor_bound(q, e)
        // @Verif use halve(q, e)
        // @Verif assert abs(power(x, 2 * q)) <= max(int)
        // @Verif use of_sum(x, q, q)
        // @Verif use of_sum(x, n - q * e, q)
        if e % 2 == 1 {
            // @Verif assert abs(power(x, n - q * e + q)) <= max(int)
            r *= p
        }
        p *= p
        e /= 2
        // @Verif ghost q *= 2
    }
    return r
}
```

## Sets, existentials and a measure that is not a number

`bit_set` is a value with `card`, `in`, `{}`, `-` and `+`, and a recursion can be measured by how much of the set is left. `exists` says a seating exists, `forall total` says the answer is the largest one.

```odin
GUESTS :: 4
Guests :: bit_set[0..<GUESTS]

/* @Verif
pair :: pred(happiness: []int, a, b: int) -> Zahl { Zahl(happiness[a * GUESTS + b]) + happiness[b * GUESTS + a] }

is_seating :: pred(happiness: []int, first, previous: int, left: Guests, total: Zahl) -> bool {
    decreases card(left)
    total == pair(happiness, previous, first) if left == {} else
        exists next in 0..<GUESTS :: next in left && is_seating(happiness, first, next, left - {next}, total - pair(happiness, previous, next))
}
*/

// @Verif requires len(happiness) == GUESTS * GUESTS && 0 <= first && first < GUESTS && 0 <= previous && previous < GUESTS
// @Verif requires forall i in 0..<len(happiness) :: -(1 << 50) <= happiness[i] && happiness[i] <= 1 << 50
// @Verif ensures is_seating(happiness, first, previous, left, result) && -(1 << 51) * (card(left) + 1) <= result && result <= (1 << 51) * (card(left) + 1)
// @Verif ensures forall total: Zahl :: is_seating(happiness, first, previous, left, total) ==> total <= result
// @Verif decreases card(left)
best_seating :: proc(happiness: []int, first, previous: int, left: Guests) -> int {
    if left == {} do return happiness[previous * GUESTS + first] + happiness[first * GUESTS + previous]
    best := min(int)
    for next in 0..<GUESTS do if next in left {
        best = max(best, happiness[previous * GUESTS + next] + happiness[next * GUESTS + previous] + best_seating(happiness, first, next, left - {next}))
    }
    return best
}
```

The original is [day13](test/advent/day13.odin), with six guests instead of four.

## Maps

A map is modelled as the pairs that are in it, so `in` and `seen[x]` work in clauses, and `defer delete` is understood. The `requires` is an `exists`: the prover has to know a solution is there before the loop may look for it.

```odin
/* @Verif
requires exists i in 0..<len(nums), j in 0..<len(nums) :: i != j && nums[i] + nums[j] == target
ensures 0 <= result[0] && result[0] < result[1] && result[1] < len(nums)
ensures nums[result[0]] + nums[result[1]] == target
*/
two_sum :: proc(nums: []int, target: int) -> [2]int {
    seen := make(map[int]int)
    defer delete(seen)
    /* @Verif
    invariant forall k in 0..<i :: nums[k] in seen
    invariant forall x: int :: x in seen ==> 0 <= seen[x] && seen[x] < i && nums[seen[x]] == x
    invariant forall j in 0..<i, k in 0..<j :: nums[k] + nums[j] != target
    */
    for i in 0..<len(nums) {
        want := target - nums[i]
        if want in seen do return {seen[want], i}
        seen[nums[i]] = i
    }
    return {}
}
```

## Strings and code units

A `string` is a slice of bytes with the length known, so `len` and `s[i]` are ordinary. Bounds come with it, which is why the empty case has to be written out.

```odin
// @Verif ensures result == (len(s) > 0 && s[0] == c)
starts_with :: proc(s: string, c: u8) -> bool {
    if len(s) == 0 do return false
    return s[0] == c
}
```

`string16` is indexed in UTF-16 code units, and only `len` and indexed reads are allowed on it; surrogates are just numbers, so the contracts of Odin's own `utf16` are arithmetic:

```text
@(Verify=core:unicode/utf16/utf16.odin:is_surrogate#53c827f0b8ed63e5)
ensures result == (0xd800 <= r && r < 0xe000)

@(Verify=core:unicode/utf16/utf16.odin:decode_surrogate_pair#126674d31194ffdb)
ensures (0xd800 <= r1 && r1 < 0xdc00 && 0xdc00 <= r2 && r2 < 0xe000) ==> (0x10000 <= result && result <= 0x10ffff)
ensures !(0xd800 <= r1 && r1 < 0xdc00 && 0xdc00 <= r2 && r2 < 0xe000) ==> result == 0xfffd
```

## Failure paths

`or_return` leaves the procedure with `ok = false` at the point where the call fails, and both sides of it are separate paths. The second call is only reached when the first one succeeds, which is exactly what the second `ensures` says.

```odin
// @Verif ensures ok == (x >= 0) && value == (x % 2 == 0)
flag :: proc(x: int) -> (value: bool, ok: bool) { return x % 2 == 0, x >= 0 }

// Without the first one the second isn't even called.
// @Verif ensures ok == (x >= 0 && (x % 2 != 0 || y >= 0))
right_of_and :: proc(x, y: int) -> (value: bool, ok: bool) {
    value = (flag(x) or_return) && (flag(y) or_return)
    return value, true
}

// @Verif ensures ok == ((x if use_first else y) >= 0)
one_of_two :: proc(use_first: bool, x, y: int) -> (value: bool, ok: bool) {
    value = (flag(x) or_return) if use_first else (flag(y) or_return)
    return value, true
}
```

## The heap: one record, two pointers

The field tag `verif:"heap"` puts the record in a shared heap model, so `a` and `b`, being equal, are the same node and see the same update through `p`.

```odin
Node :: struct {
    next: ^Node `verif:"heap"`,
    kids: []^Node,
}

/* @Verif
requires a != nil && a == b && len(a.kids) > 0
ensures b.next == old(a.kids[0]) && b.kids[0] == nil
*/
take_child :: proc(a, b: ^Node) {
    p := a
    p.next = p.kids[0]
    p.kids[0] = nil
}
```

The same model gives [a finite chain witness](test/toccata/list_removal/list_removal.odin), [a termination measure on cycles](test/toccata/schorr_waite/schorr_waite.odin), and the tagged `Expression :: union { … }` that three register allocators are proved over in [registers](test/toccata/registers/registers.odin).

## Floating point, both ways

The default model is a finite `Real` with rounding bounds, which is what an error-bound proof wants. Sterbenz's theorem, as stated and proved:

```odin
/* @Verif
requires y/2 <= x && x <= 2*y
ensures result == x - y
*/
sterbenz :: proc(x, y: f32) -> f32 {
    return x - y
}
```

`./1prover test/boldo/sterbenz/sterbenz.odin -all` answers `proved  if no float is NaN or infinite`. When the bits are what matters, `-ieee` switches to typed `f32`/`f64` with NaNs, infinities and signed zeros:

```odin
// @Verif requires fp_is_finite(x) && x != 0
// @Verif ensures result == 1
self_ratio :: proc(x: f64) -> f64 { return x / x }
```

## When a promise is broken

The answer is not a shrug: the prover hands back an input and what the code does with it.

```odin
// @Verif ensures result >= x
double :: proc(x: int) -> int { return x * 2 }
```

```text
broken.odin:4: WRONG in double: the return breaks 'ensures result >= x'
      4 | double :: proc(x: int) -> int { return x * 2 }
  with x = -1, it returns -2
```

The same happens to the caller that ignores a `requires`, without any spec of its own:

```odin
// @Verif requires x >= 0
root :: proc(x: int) -> int { return x }

// @Verif ensures result >= 0
caller :: proc() -> int { return root(-1) }
```

```text
calls.odin:7: WRONG in caller: the call of root breaks its 'requires x >= 0'
      7 | caller :: proc() -> int { return root(-1) }
```

## Sidecar files: the same language, outside the binary

A `.1prover` file repeats the package and the imports, then attaches blocks to procedures by path, name and a hash of what they contain. It has everything inline comments have, plus `where` for the type parameters and `label` for naming a point, so `at(a, before)` is the slice as it was there. This is the whole contract of `slice.sort_by`'s insertion sort, from [collections](collections/core/slice/insertion_sort.1prover) (its header comment left out):

```text
package slice

@(Verify=core:slice/hodgepodge_sort.odin:hodgepodge_insertion_sort#a1bb01b76ae78956)
where P == proc(i, j: E) -> bool, KIND == .Less
requires is_strict_weak_order(call)
ensures is_permutation(old(a), a)
ensures is_sorted(a, call)

@(Verify=core:slice/hodgepodge_sort.odin:hodgepodge_insertion_sort:2#9cce1fb9c0c7c0b4)
invariant is_permutation(old(a), a)
invariant forall x in 0..<i, y in x..<i :: !call(a[y], a[x])

@(Verify=core:slice/hodgepodge_sort.odin:hodgepodge_insertion_sort:5#537dfdfb00f95ca1)
invariant 0 <= j && j <= i
invariant is_permutation(old(a), with_element(a, j, item))
invariant forall x in 0..=i, y in x..=i :: x != j && y != j ==> !call(a[y], a[x])
invariant forall y in j + 1..=i :: call(item, a[y])

@(Verify=core:slice/hodgepodge_sort.odin:hodgepodge_insertion_sort:6#62c4b5698b205058)
label before

@(Verify=core:slice/hodgepodge_sort.odin:hodgepodge_insertion_sort:7#1dbec46d0e06c5fb)
assert is_swapped(with_element(at(a, before), j, item), with_element(a, j - 1, item), j - 1, j)
```

Move the procedure and the hash stops matching; the prover looks for the new place by the hash and the lines around it, and writes the new one in. A wrong guess costs nothing, because the code is proved again either way.

## Saying "trust me"

`trusted` accepts a clause without a proof and reports it as trusted, never as proved. It exists for bodies the verifier cannot execute, like these SIMD byte searches in Odin's `core:strings`:

```text
@(Verify=core:strings/strings.odin:index_byte#324316c4adfd1716)
trusted
ensures res == -1 || (0 <= res && res < len(s) && s[res] == c)
ensures res >= 0 ==> forall i in 0..<res :: s[i] != c
ensures res == -1 ==> forall i in 0..<len(s) :: s[i] != c
```

Every other declaration in that package is proved, and `make self` fails if a third trusted result ever appears.

## The same language over Odin's library

Nothing above is special to a test directory. `collections/` holds sidecars for the real `core:` and `base:` sources, 40 files and 177 procedures and lemmas, 164 proved and 13 trusted, and `core:bytes` is a good sample of how little a contract needs to say:

```text
@(Verify=core:bytes/bytes.odin:has_prefix#65372ae8cce1cb7a)
ensures result == (len(s) >= len(prefix) && forall k in 0..<len(prefix) :: s[k] == prefix[k])
```

## Running it

`./1prover path` proves a file or a directory; `-all` lists every result, `-inferred` shows the invariants it found, `-only:name` narrows the work, `-no-cache` ignores earlier answers, `-json` puts a machine-readable report on stdout, and `./1prover -help` prints every flag with what it does. `make` builds `./1prover` from an Odin toolchain and a Z3 5.1.0 `libz3.a` reachable at `z3/libz3.a`; `make release` builds the same binary faster, `make wrong` runs the negative controls, `make verdicts` rewrites [test/STATUS.md](test/STATUS.md), and `make self` proves the verifier with itself.

## Where the rest of the examples are

```text
test/logicgallery/         propositions: sets, quantifiers, induction
test/toccata/              the Why3 gallery, ported proof for proof
test/advent/               a month of small programs with contracts
test/why3/                 sorting, lists, trees, with permutation proofs
test/collections/          the verifier's own data-structure tests
collections/               contracts for Odin's core: and base: sources
1prover_formalisation/     the verifier's own contracts
```

The suite was last run on 30 December 2026: 236 units, 1,938 declarations, 1,608 proved, 4 trusted, 2 supposed, 143 wrong, 176 not proved and 5 not verified, with 0 audit errors. [test/STATUS.md](test/STATUS.md) lists every unit and its verdict; [test/FRICTIONS.md](test/FRICTIONS.md) says what does not work yet.

## Provenance

Personal research project. Odin, Z3, Why3, the Toccata gallery and Odin's `core:` library keep their own licenses and provenance. If you find a false proof, preserve the smallest reproducer before fixing it — that is the most valuable contribution this project can receive.
