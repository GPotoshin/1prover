package coverage

// The only possible witness is zero. The normal proof should fail and -test should say why.
// @Verif ensures exists i in 0..<1 :: (1 << i) == result
exclusive_wrong :: proc() -> int { return 2 }

main :: proc() {
	for i in 0..<1 do assert(1 << uint(i) != exclusive_wrong())
}
