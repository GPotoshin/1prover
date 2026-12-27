package bit_fields

// The bits from 'low' to low + size - 1 of a number, like the fields in the registers of a device

/* @Verif
bit :: pred(x: u64, i: uint) -> bool { x >> i & 1 == 1 }
*/

/* @Verif
requires 0 < size && size <= 64 && low <= 64 - size
ensures forall i: uint :: i < 64 ==> bit(result, i) == (i < size && bit(x, i + low))
*/
get_field :: proc(x: u64, low, size: uint) -> u64 {
	mask := max(u64) >> (64 - size)
	return x >> low & mask
}

/* @Verif
requires 0 < size && size <= 64 && low <= 64 - size
ensures forall i: uint :: i < 64 ==> bit(result, i) == (bit(v, i - low) if low <= i && i < low + size else bit(x, i))
*/
set_field :: proc(x: u64, low, size: uint, v: u64) -> u64 {
	mask := max(u64) >> (64 - size)
	return x &~ (mask << low) | (v & mask) << low
}
