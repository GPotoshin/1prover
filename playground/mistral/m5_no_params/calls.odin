package m5_no_params

// @Verif ensures result == 5
caller :: proc() -> int { return helper() }
// @Verif ensures result == 4
helper :: proc() -> int { return 3 }
