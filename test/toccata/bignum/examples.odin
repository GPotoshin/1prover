package bignum

import "core:fmt"

from_int :: proc(n, base: int) -> ^Digits { return nil if n == 0 else new_clone(Digits{n % base, from_int(n / base, base)}) }

to_int :: proc(n: ^Digits, base: int) -> int { return 0 if n == nil else n.first + base * to_int(n.next, base) }

main :: proc() {
	context.allocator = context.temp_allocator
	for base in ([]int{2, 3, 10, 1 << 31}) {
		for a in 0..<200 do for b in 0..<200 {
			sum := add(from_int(a * 37, base), from_int(b * 91, base), base)
			assert(to_int(sum, base) == a * 37 + b * 91)
			last := sum
			for last != nil && last.next != nil do last = last.next
			assert(last == nil || last.first != 0)
		}
		free_all(context.temp_allocator)
	}
	nines := add(from_int(999_999, 10), from_int(1, 10), 10)
	for d := nines; d != nil; d = d.next do fmt.print(d.first)
	fmt.println(" is 999999 + 1, the smallest digit first")
}
