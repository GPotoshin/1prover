package logic

/* @Verif
larger :: lemma(x: Zahl) { ensures x + 1 > x }
larger_wrong :: lemma(x: int) { ensures x + 1 > x }
nonnegative :: lemma(x: Nat) { ensures x >= 0 }
negative_wrong :: lemma(x: int) { ensures x >= 0 use nonnegative(x) }
reuse_wrong :: lemma(x: int) { ensures x + 1 > x use larger(x) }
natural_subtraction :: lemma(x: Nat) { ensures x == 0 ==> x - 1 == -1 }
narrow_wrong :: lemma(x: int) { ensures int(u8(x)) == x }
narrow :: lemma(x: int) { requires 0 <= x && x < 256 ensures int(u8(x)) == x }
repeat_cast :: lemma(x: int) { ensures int(u8(int(u8(x)))) == int(u8(x)) }
*/
