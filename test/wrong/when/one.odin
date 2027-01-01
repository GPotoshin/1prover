package wrong_branches

// With the MODE of the other file this would be right.
@(private="file") MODE :: 1
when MODE == 1 { ONE :: 10 } else { ONE :: 20 }

// @Verif ensures result == 20 + SHARED
one_wrong :: proc() -> int { return ONE + SHARED }
