package multiprecision

// @Verif ensures value(a, len(a)) == 0
set_to_zero :: proc(a: []u64) {
	for i in 0..<len(a) do a[i] = 0
}

// @Verif requires len(result) == len(a) && is_disjoint(result, a)
// @Verif ensures value(result, len(a)) == value(a, len(a))
copy_limbs :: proc(result, a: []u64) {
	for i in 0..<len(a) do result[i] = a[i]
}

// How many limbs the number needs, without the zeros at the end
// @Verif ensures 0 <= result && result <= len(a) && value(a, result) == value(a, len(a))
// @Verif ensures result > 0 ==> a[result-1] != 0
needed_limbs :: proc(a: []u64) -> int {
	n := len(a)
	for n > 0 && a[n-1] == 0 do n -= 1
	return n
}
