package m5_no_params

// @Verif ensures result == 7
seven :: proc() -> int { return 3 }

// @Verif ensures result == ""
greeting :: proc() -> string { return "hi" }

// @Verif ensures result == 2
pair :: proc() -> (int, int) { return 1, 3 }

// @Verif ensures flag == 1
nothing :: proc() -> (flag: int) { return }
